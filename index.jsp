<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.util.*, pethome.*" %>
<%
    // =========================================
    // index.jsp - Home Page
    // =========================================

    // Database se sabse naye 4 pets lena
    List<Map<String, Object>> pets = DB.query("SELECT * FROM pets ORDER BY id DESC LIMIT 4");

    // Chhoti ginti dikhane ke liye (home page pe)
    int petCount    = DB.count("SELECT COUNT(*) FROM pets");
    int cityCount   = DB.count("SELECT COUNT(DISTINCT location) FROM pets");
    int fosterCount = DB.count("SELECT COUNT(*) FROM users WHERE role = 'foster'");

    String pageTitle = "Home";
%>
<%@ include file="/WEB-INF/includes/header.jspf" %>

    <!-- Hero Section -->
    <section class="hero">
        <div class="big-emoji">🐶 🐱</div>
        <h1>Find Your New Best Friend</h1>
        <p>Adopt a pet, foster a pet, and give them a loving home.</p>
        <a href="search.jsp" class="btn">Search Pets</a>
        <% if (loginId == null) { %>
            <a href="register.jsp" class="btn btn-outline">Join Us</a>
        <% } %>
    </section>

    <!-- Numbers Section (database se ginti) -->
    <section class="stats">
        <div><b><%= petCount %></b><span>Pets waiting for a home</span></div>
        <div><b><%= cityCount %></b><span>Cities</span></div>
        <div><b><%= fosterCount %></b><span>Fosters</span></div>
    </section>

    <!-- How It Works Section -->
    <section class="section">
        <h2>How It Works</h2>
        <div class="features">
            <div class="feature-box">
                <div class="icon">🏠</div>
                <h3>Foster</h3>
                <p>A foster takes care of a pet for some time and posts the pet on the website for adoption.</p>
            </div>
            <div class="feature-box">
                <div class="icon">🔍</div>
                <h3>Seeker</h3>
                <p>A seeker searches for pets by type, age and location and adopts the one they like.</p>
            </div>
            <div class="feature-box">
                <div class="icon">🛡️</div>
                <h3>Admin</h3>
                <p>The admin manages users and pet posts and keeps the website safe.</p>
            </div>
        </div>
    </section>

    <!-- Recent Pets Section (database se) -->
    <section class="section">
        <h2>Recently Added Pets</h2>
        <div class="pet-list">
            <% for (Map<String, Object> pet : pets) { %>
                <%@ include file="/WEB-INF/includes/pet-card.jspf" %>
            <% } %>
        </div>
        <p style="text-align:center; margin-top:20px;">
            <a href="search.jsp" class="btn">View All Pets</a>
        </p>
    </section>

<%@ include file="/WEB-INF/includes/footer.jspf" %>
