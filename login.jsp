<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.util.*, pethome.*" %>
<%
    // =========================================
    // login.jsp - Login Page
    // Email + password check karke user ko login karta hai (session mein save)
    // =========================================
    request.setCharacterEncoding("UTF-8");

    String error = "";

    if ("POST".equals(request.getMethod())) {

        String email = Util.clean(request.getParameter("email"));
        String pass  = request.getParameter("password");
        if (pass == null) pass = "";

        // 1. Is email wala user database mein dhundhna
        List<Map<String, Object>> rows = DB.query("SELECT * FROM users WHERE email = ?", email);
        Map<String, Object> user = rows.isEmpty() ? null : rows.get(0);

        // 2. User mila aur password sahi hai?
        //    Password.verify() likhe hue password ko saved hash se match karta hai
        if (user != null && Password.verify(pass, (String) user.get("password"))) {

            // 3. User ki details session mein save karna (ab user "logged in" hai)
            session.setAttribute("userId", user.get("id"));
            session.setAttribute("name", user.get("name"));
            session.setAttribute("role", user.get("role"));

            // 4. Role ke hisaab se sahi page pe bhejna
            String role = (String) user.get("role");
            if (role.equals("admin")) {
                response.sendRedirect("admin.jsp");
            } else if (role.equals("foster")) {
                response.sendRedirect("post-pet.jsp");
            } else {
                response.sendRedirect("search.jsp");
            }
            return;   // aage ka page nahi banana
        } else {
            error = "Wrong email or password.";
        }
    }

    String pageTitle = "Login";
%>
<%@ include file="/WEB-INF/includes/header.jspf" %>

    <div class="form-box">
        <h2>Login to PetHome</h2>

        <% if (!error.isEmpty()) { %>
            <p class="msg msg-error"><%= Util.safe(error) %></p>
        <% } %>

        <form action="login.jsp" method="post">

            <label for="loginEmail">Email</label>
            <input type="email" id="loginEmail" name="email" placeholder="Enter your email" required>

            <label for="loginPassword">Password</label>
            <input type="password" id="loginPassword" name="password" placeholder="Enter your password" required>

            <button type="submit" class="btn">Login</button>
        </form>

        <p class="small-text">New user? <a href="register.jsp">Register here</a></p>
        <p class="small-text" style="font-size:13px; color:#777;">
            Your role (Foster / Seeker / Admin) is taken from your account automatically.
        </p>

        <!-- Demo accounts (college presentation mein jaldi login karne ke liye) -->
        <div class="demo-box">
            <b>Demo accounts</b>
            <table>
                <tr><td>Admin</td><td>admin@pethome.com</td><td>admin123</td></tr>
                <tr><td>Foster</td><td>foster@pethome.com</td><td>foster123</td></tr>
                <tr><td>Seeker</td><td>seeker@pethome.com</td><td>seeker123</td></tr>
            </table>
        </div>
    </div>

<%@ include file="/WEB-INF/includes/footer.jspf" %>
