<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.util.*, pethome.*" %>
<%
    // =========================================
    // admin.jsp - Admin Panel
    // Admin saare users aur saare pets dekh sakta hai aur delete kar sakta hai
    // =========================================
    request.setCharacterEncoding("UTF-8");

    // Sirf Admin hi ye page khol sakta hai
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    if (!"admin".equals(session.getAttribute("role"))) {
        out.print("Only Admin can open this page. <a href='index.jsp'>Go Home</a>");
        return;
    }

    int adminId = (Integer) session.getAttribute("userId");
    String message = "";

    // ---------- Pet delete karna ----------
    if ("POST".equals(request.getMethod()) && request.getParameter("delete_pet") != null) {
        int petId = Util.toInt(request.getParameter("delete_pet"));
        DB.update("DELETE FROM pets WHERE id = ?", petId);
        message = "Pet deleted.";
    }

    // ---------- User delete karna ----------
    if ("POST".equals(request.getMethod()) && request.getParameter("delete_user") != null) {
        int delUserId = Util.toInt(request.getParameter("delete_user"));

        if (delUserId == adminId) {
            message = "You cannot delete your own account.";
        } else {
            // User delete hote hi uske pets bhi delete ho jaate hain
            // (database.sql mein "ON DELETE CASCADE" ki wajah se)
            DB.update("DELETE FROM users WHERE id = ?", delUserId);
            message = "User and their pets deleted.";
        }
    }

    // ---------- Ginti (count) dikhane ke liye ----------
    int totalUsers   = DB.count("SELECT COUNT(*) FROM users");
    int totalFosters = DB.count("SELECT COUNT(*) FROM users WHERE role = 'foster'");
    int totalSeekers = DB.count("SELECT COUNT(*) FROM users WHERE role = 'seeker'");
    int totalPets    = DB.count("SELECT COUNT(*) FROM pets");

    // ---------- Saare users aur pets ----------
    List<Map<String, Object>> users = DB.query("SELECT * FROM users ORDER BY id DESC");
    List<Map<String, Object>> pets  = DB.query(
        "SELECT pets.*, users.name AS owner_name " +
        "FROM pets JOIN users ON pets.user_id = users.id " +
        "ORDER BY pets.id DESC");

    String pageTitle = "Admin Panel";
%>
<%@ include file="/WEB-INF/includes/header.jspf" %>

    <div class="page-title">
        <h1>🛡️ Admin Panel</h1>
        <p>Welcome, <%= Util.safe(loginName) %></p>
    </div>

    <section class="section">

        <% if (!message.isEmpty()) { %>
            <p class="msg msg-success"><%= Util.safe(message) %></p>
        <% } %>

        <!-- Stats boxes -->
        <div class="features">
            <div class="feature-box"><div class="icon">👥</div><h3><%= totalUsers %></h3><p>Total Users</p></div>
            <div class="feature-box"><div class="icon">🏠</div><h3><%= totalFosters %></h3><p>Fosters</p></div>
            <div class="feature-box"><div class="icon">🔍</div><h3><%= totalSeekers %></h3><p>Seekers</p></div>
            <div class="feature-box"><div class="icon">🐾</div><h3><%= totalPets %></h3><p>Pets Posted</p></div>
        </div>

        <!-- Users table -->
        <h2 style="margin-top:40px;">All Users</h2>
        <table class="data-table">
            <tr>
                <th>ID</th><th>Name</th><th>Email</th><th>Phone</th><th>City</th><th>Role</th><th>Action</th>
            </tr>
            <% for (Map<String, Object> u : users) { %>
                <tr>
                    <td><%= u.get("id") %></td>
                    <td><%= Util.safe(u.get("name")) %></td>
                    <td><%= Util.safe(u.get("email")) %></td>
                    <td><%= Util.safe(u.get("phone")) %></td>
                    <td><%= Util.safe(u.get("city")) %></td>
                    <td><span class="tag"><%= Util.safe(u.get("role")) %></span></td>
                    <td>
                        <% if ((Integer) u.get("id") != adminId) { %>
                            <form method="post" action="admin.jsp" onsubmit="return confirm('Delete this user and all their pets?');">
                                <input type="hidden" name="delete_user" value="<%= u.get("id") %>">
                                <button type="submit" class="btn btn-small btn-danger">Delete</button>
                            </form>
                        <% } else { %>
                            (You)
                        <% } %>
                    </td>
                </tr>
            <% } %>
        </table>

        <!-- Pets table -->
        <h2 style="margin-top:40px;">All Pet Posts</h2>
        <table class="data-table">
            <tr>
                <th>ID</th><th>Pet Name</th><th>Type</th><th>Age</th><th>Location</th><th>Posted By</th><th>Action</th>
            </tr>
            <% for (Map<String, Object> p : pets) { %>
                <tr>
                    <td><%= p.get("id") %></td>
                    <td><a href="pet.jsp?id=<%= p.get("id") %>"><%= Util.safe(p.get("name")) %></a></td>
                    <td><%= Util.safe(p.get("type")) %></td>
                    <td><%= Util.safe(p.get("age")) %></td>
                    <td><%= Util.safe(p.get("location")) %></td>
                    <td><%= Util.safe(p.get("owner_name")) %></td>
                    <td>
                        <form method="post" action="admin.jsp" onsubmit="return confirm('Delete this pet?');">
                            <input type="hidden" name="delete_pet" value="<%= p.get("id") %>">
                            <button type="submit" class="btn btn-small btn-danger">Delete</button>
                        </form>
                    </td>
                </tr>
            <% } %>
        </table>
    </section>

<%@ include file="/WEB-INF/includes/footer.jspf" %>
