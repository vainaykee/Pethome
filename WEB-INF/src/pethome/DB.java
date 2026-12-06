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
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class DB {

    // XAMPP ki default MySQL settings
    private static final String URL =
        "jdbc:mysql://localhost:3306/pethome?useSSL=false&allowPublicKeyRetrieval=true&characterEncoding=UTF-8";
    private static final String USER = "root";      // XAMPP ka default user
    private static final String PASSWORD = "";      // XAMPP mein root ka password khaali hota hai

    // MySQL se naya connection banana
    public static Connection getConnection() throws SQLException {
        try {
            // MySQL JDBC driver load karna (WEB-INF/lib/mysql-connector-j.jar se)
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL driver not found. Put mysql-connector-j jar in WEB-INF/lib.", e);
        }
        return DriverManager.getConnection(URL, USER, PASSWORD);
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
