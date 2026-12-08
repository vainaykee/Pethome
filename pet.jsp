<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.util.*, pethome.*" %>
<%
    // =========================================
    // pet.jsp - Ek pet ki poori details + Foster ka contact
    // URL: pet.jsp?id=3
    // =========================================

    // 1. URL se pet ki id lena (toInt = number mein badalna)
    int id = Util.toInt(request.getParameter("id"));

    // 2. Pet ki details + usko post karne wale foster ki details (JOIN)
    List<Map<String, Object>> rows = DB.query(
        "SELECT pets.*, users.name AS owner_name, users.phone, users.email, users.city " +
        "FROM pets JOIN users ON pets.user_id = users.id " +
        "WHERE pets.id = ?", id);
    Map<String, Object> pet = rows.isEmpty() ? null : rows.get(0);

    String pageTitle = (pet != null) ? (String) pet.get("name") : "Pet Not Found";
%>
<%@ include file="/WEB-INF/includes/header.jspf" %>

    <% if (pet == null) { %>

        <div class="form-box">
            <h2>Pet not found 😿</h2>
            <p class="small-text"><a href="search.jsp">Go back to Search</a></p>
        </div>

    <% } else { %>

        <div class="form-box pet-detail">
            <div class="pet-img">
                <% if (pet.get("photo") != null && !pet.get("photo").toString().isEmpty()) { %>
                    <img src="uploads/<%= Util.safe(pet.get("photo")) %>" alt="<%= Util.safe(pet.get("name")) %>">
                <% } else { %>
                    <%= Util.petEmoji(pet.get("type")) %>
                <% } %>
            </div>

            <h2><%= Util.safe(pet.get("name")) %></h2>

            <table class="detail-table">
                <tr><th>Type</th>     <td><%= Util.safe(pet.get("type")) %></td></tr>
                <tr><th>Breed</th>    <td><%= Util.safe(pet.get("breed")) %></td></tr>
                <tr><th>Age</th>      <td><%= Util.safe(pet.get("age")) %></td></tr>
                <tr><th>Gender</th>   <td><%= Util.safe(pet.get("gender")) %></td></tr>
                <tr><th>Location</th> <td><%= Util.safe(pet.get("location")) %></td></tr>
                <tr><th>About</th>    <td><%= Util.safe(pet.get("about")) %></td></tr>
                <tr><th>Posted On</th><td><%= Util.formatDate(pet.get("created_at")) %></td></tr>
            </table>

            <h3 style="margin-top:20px; color:#c4621c;">📞 Contact Foster to Adopt</h3>

            <% if (loginId != null) { %>
                <!-- Login user ko hi foster ka contact dikhta hai -->
                <table class="detail-table">
                    <tr><th>Name</th>  <td><%= Util.safe(pet.get("owner_name")) %></td></tr>
                    <tr><th>Phone</th> <td><%= Util.safe(pet.get("phone")) %></td></tr>
                    <tr><th>Email</th> <td><%= Util.safe(pet.get("email")) %></td></tr>
                    <tr><th>City</th>  <td><%= Util.safe(pet.get("city")) %></td></tr>
                </table>
            <% } else { %>
                <p class="msg msg-error">Please <a href="login.jsp">login</a> to see the foster's contact details.</p>
            <% } %>

            <p class="small-text"><a href="search.jsp">&larr; Back to Search</a></p>
        </div>

    <% } %>

<%@ include file="/WEB-INF/includes/footer.jspf" %>
