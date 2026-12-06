package pethome;

// =========================================
// DB.java - Database Connection (JDBC)
// Saare JSP pages database ka kaam isi class se karte hain.
// =========================================

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Statement;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class DB {

    // Database settings.
    // Laptop (XAMPP) pe: neeche wali default values use hoti hain.
    // Online (Render) pe: values environment variables DB_URL, DB_USER, DB_PASSWORD se aati hain.
    private static final String URL = env("DB_URL",
        "jdbc:mysql://localhost:3306/pethome?useSSL=false&allowPublicKeyRetrieval=true&characterEncoding=UTF-8");
    private static final String USER = env("DB_USER", "root");        // XAMPP ka default user
    private static final String PASSWORD = env("DB_PASSWORD", "");   // XAMPP mein root ka password khaali hota hai

    // Online database khaali ho to pehli baar tables + sample data apne aap banana
    // (DB_SETUP_FILE = database.sql ka path; laptop pe ye set nahi hota, wahan phpMyAdmin se import karte hain)
    private static boolean setupDone = false;

    // Environment variable padhna; na ho to default value
    private static String env(String name, String defaultValue) {
        String value = System.getenv(name);
        return (value == null || value.isEmpty()) ? defaultValue : value;
    }

    // MySQL se naya connection banana
    public static Connection getConnection() throws SQLException {
        try {
            // MySQL JDBC driver load karna (WEB-INF/lib/mysql-connector-j.jar se)
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL driver not found. Put mysql-connector-j jar in WEB-INF/lib.", e);
        }
        Connection con = DriverManager.getConnection(URL, USER, PASSWORD);
        if (!setupDone) {
            setupTables(con);
        }
        return con;
    }

    // Agar "users" table nahi hai to database.sql chala ke tables banana
    private static synchronized void setupTables(Connection con) throws SQLException {
        if (setupDone) return;
        String file = System.getenv("DB_SETUP_FILE");
        if (file != null && !file.isEmpty()) {
            boolean hasTables;
            try (ResultSet rs = con.getMetaData().getTables(con.getCatalog(), null, "users", null)) {
                hasTables = rs.next();
            }
            if (!hasTables) {
                String sqlText;
                try {
                    sqlText = new String(Files.readAllBytes(Paths.get(file)), StandardCharsets.UTF_8);
                } catch (IOException e) {
                    throw new SQLException("Cannot read " + file, e);
                }
                // "--" wale comments hatana, phir ";" pe tod ke ek-ek statement chalana
                sqlText = sqlText.replaceAll("--[^\\n]*", "");
                try (Statement st = con.createStatement()) {
                    for (String sql : sqlText.split(";")) {
                        String s = sql.trim();
                        String upper = s.toUpperCase();
                        // Online database pehle se bana hota hai, isliye DROP/CREATE DATABASE aur USE chhod do
                        if (s.isEmpty() || upper.startsWith("DROP DATABASE")
                                || upper.startsWith("CREATE DATABASE") || upper.startsWith("USE ")) {
                            continue;
                        }
                        st.execute(s);
                    }
                }
            }
        }
        setupDone = true;
    }

    // SELECT query chalana. Har row ek Map hoti hai: column ka naam -> value
    // Example: DB.query("SELECT * FROM pets WHERE type = ?", "Dog")
    public static List<Map<String, Object>> query(String sql, Object... params) throws SQLException {
        List<Map<String, Object>> rows = new ArrayList<>();

        // try-with-resources: kaam khatam hote hi connection apne aap band ho jata hai
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            // ? ki jagah values bharna (SQL Injection se bachav)
            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }

            try (ResultSet rs = ps.executeQuery()) {
                ResultSetMetaData meta = rs.getMetaData();
                while (rs.next()) {
                    Map<String, Object> row = new HashMap<>();
                    for (int c = 1; c <= meta.getColumnCount(); c++) {
                        row.put(meta.getColumnLabel(c), rs.getObject(c));
                    }
                    rows.add(row);
                }
            }
        }
        return rows;
    }

    // INSERT / UPDATE / DELETE chalana. Kitni rows badli, wo number wapas deta hai
    public static int update(String sql, Object... params) throws SQLException {
        try (Connection con = getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }
            return ps.executeUpdate();
        }
    }

    // COUNT(*) jaisi query ka ek number lena
    public static int count(String sql, Object... params) throws SQLException {
        List<Map<String, Object>> rows = query(sql, params);
        Object value = rows.get(0).values().iterator().next();
        return ((Number) value).intValue();
    }
}
