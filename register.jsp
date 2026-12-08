<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.util.*, pethome.*" %>
<%
    // =========================================
    // register.jsp - Registration Page
    // Form bhara jaata hai -> data "users" table mein save hota hai
    // =========================================
    request.setCharacterEncoding("UTF-8");

    String error = "";
    String success = "";

    // Jab form submit ho (method POST)
    if ("POST".equals(request.getMethod())) {

        // 1. Form se data lena (clean = null hata ke aage-peeche ke space hatana)
        String role  = Util.clean(request.getParameter("role"));
        String name  = Util.clean(request.getParameter("name"));
        String email = Util.clean(request.getParameter("email"));
        String phone = Util.clean(request.getParameter("phone"));
        String city  = Util.clean(request.getParameter("city"));
        String pass  = request.getParameter("password");
        if (pass == null) pass = "";

        // 2. Check karna (validation)
        if (!role.equals("foster") && !role.equals("seeker") && !role.equals("admin")) {
            error = "Please select Foster, Seeker or Admin.";
        } else if (name.isEmpty() || email.isEmpty() || phone.isEmpty() || city.isEmpty()) {
            error = "Please fill all the fields.";
        } else if (!email.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")) {
            error = "Please enter a valid email.";
        } else if (!phone.matches("^[0-9]{10}$")) {
            error = "Phone number must be 10 digits.";
        } else if (pass.length() < 6) {
            error = "Password must be at least 6 characters.";
        }

        // 3. Check karna ki ye email pehle se registered to nahi
        else if (!DB.query("SELECT id FROM users WHERE email = ?", email).isEmpty()) {
            error = "This email is already registered. Please login.";
        }

        else {
            // 4. Password ko seedha save nahi karte, "hash" (code) bana ke save karte hain
            String hashedPass = Password.hash(pass);

            // 5. Naya user database mein INSERT karna
            //    ? ki jagah values DB class bharti hai (PreparedStatement = SQL Injection se bachav)
            DB.update("INSERT INTO users (name, email, phone, city, password, role) VALUES (?, ?, ?, ?, ?, ?)",
                      name, email, phone, city, hashedPass, role);
            success = "Registration successful! You can now login.";
        }
    }

    // Error aaya ho to user ka bhara hua data form mein wapas dikhana (dobara na likhna pade)
    String old = error.isEmpty() ? "" : "keep";
    String oldRole = old.isEmpty() ? "" : Util.clean(request.getParameter("role"));

    String pageTitle = "Register";
%>
<%@ include file="/WEB-INF/includes/header.jspf" %>

    <div class="form-box">
        <h2>Create an Account</h2>

        <!-- Error / Success message -->
        <% if (!error.isEmpty()) { %>
            <p class="msg msg-error"><%= Util.safe(error) %></p>
        <% } %>
        <% if (!success.isEmpty()) { %>
            <p class="msg msg-success"><%= Util.safe(success) %> <a href="login.jsp">Login here</a></p>
        <% } %>

        <form action="register.jsp" method="post">

            <label>Register As</label>
            <div class="role-options">
                <label><input type="radio" name="role" value="foster" <%= oldRole.equals("foster") ? "checked" : "" %> required> 🏠 Foster</label>
                <label><input type="radio" name="role" value="seeker" <%= oldRole.equals("seeker") ? "checked" : "" %>> 🔍 Seeker</label>
                <label><input type="radio" name="role" value="admin" <%= oldRole.equals("admin") ? "checked" : "" %>> 🛡️ Admin</label>
            </div>

            <label for="name">Full Name</label>
            <input type="text" id="name" name="name" value="<%= old.isEmpty() ? "" : Util.safe(request.getParameter("name")) %>" placeholder="Enter your name" required>

            <label for="email">Email</label>
            <input type="email" id="email" name="email" value="<%= old.isEmpty() ? "" : Util.safe(request.getParameter("email")) %>" placeholder="Enter your email" required>

            <label for="phone">Phone Number</label>
            <input type="tel" id="phone" name="phone" value="<%= old.isEmpty() ? "" : Util.safe(request.getParameter("phone")) %>" placeholder="10 digit phone number" pattern="[0-9]{10}" required>

            <label for="city">City</label>
            <input type="text" id="city" name="city" value="<%= old.isEmpty() ? "" : Util.safe(request.getParameter("city")) %>" placeholder="Enter your city" required>

            <label for="password">Password</label>
            <input type="password" id="password" name="password" placeholder="Minimum 6 characters" minlength="6" required>

            <button type="submit" class="btn">Register</button>
        </form>

        <p class="small-text">Already have an account? <a href="login.jsp">Login here</a></p>
    </div>

<%@ include file="/WEB-INF/includes/footer.jspf" %>
