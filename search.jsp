<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.util.*, pethome.*" %>
<%
    // =========================================
    // search.jsp - Search Pets Page
    // Filter (type, age, location) ke hisaab se database se pets nikalta hai
    // =========================================
    request.setCharacterEncoding("UTF-8");

    // 1. URL se filter values lena (jaise search.jsp?type=Dog&age=young&location=Delhi)
    String type     = Util.clean(request.getParameter("type"));
    String age      = Util.clean(request.getParameter("age"));
    String location = Util.clean(request.getParameter("location"));

    // 2. SQL query banana. "WHERE 1=1" se shuru karte hain taaki
    //    har filter ke liye aaram se "AND ..." jod sakein
    String sql = "SELECT * FROM pets WHERE 1=1";
    List<Object> values = new ArrayList<>();   // ? ki jagah aane wali values

    if (!type.isEmpty()) {
        sql += " AND type = ?";
        values.add(type);
    }
    if (!age.isEmpty()) {
        sql += " AND age_group = ?";
        values.add(age);
    }
    if (!location.isEmpty()) {
        sql += " AND location = ?";
        values.add(location);
    }
    sql += " ORDER BY id DESC";

    // 3. Query chalana
    List<Map<String, Object>> pets = DB.query(sql, values.toArray());
    int count = pets.size();

    // 4. Location dropdown ke liye database mein jitni cities hain wo lena
    List<Map<String, Object>> cities = DB.query("SELECT DISTINCT location FROM pets ORDER BY location");

    String pageTitle = "Search Pets";
%>
<%@ include file="/WEB-INF/includes/header.jspf" %>

    <div class="page-title">
        <h1>Search Pets</h1>
        <p>Use the filters to find the right pet for you</p>
    </div>

    <section class="section">
        <!-- Filter Box (GET method: filters URL mein dikhte hain) -->
        <form class="filter-box" action="search.jsp" method="get">
            <div class="filter-item">
                <label for="petType">Pet Type</label>
                <select id="petType" name="type">
                    <option value="">All</option>
                    <option value="Dog" <%= Util.selected(type, "Dog") %>>Dog</option>
                    <option value="Cat" <%= Util.selected(type, "Cat") %>>Cat</option>
                    <option value="Other" <%= Util.selected(type, "Other") %>>Other</option>
                </select>
            </div>

            <div class="filter-item">
                <label for="petAge">Age</label>
                <select id="petAge" name="age">
                    <option value="">Any Age</option>
                    <option value="baby" <%= Util.selected(age, "baby") %>>Below 1 Year</option>
                    <option value="young" <%= Util.selected(age, "young") %>>1 - 3 Years</option>
                    <option value="adult" <%= Util.selected(age, "adult") %>>Above 3 Years</option>
                </select>
            </div>

            <div class="filter-item">
                <label for="petLocation">Location</label>
                <select id="petLocation" name="location">
                    <option value="">All Cities</option>
                    <% for (Map<String, Object> c : cities) {
                           String city = (String) c.get("location"); %>
                        <option value="<%= Util.safe(city) %>" <%= Util.selected(location, city) %>>
                            <%= Util.safe(city) %>
                        </option>
                    <% } %>
                </select>
            </div>

            <div class="filter-item">
                <button type="submit" class="btn">🔍 Search</button>
                <a href="search.jsp" class="btn btn-outline">Reset</a>
            </div>
        </form>

        <p class="result-count"><%= count %> pet(s) found</p>

        <% if (count == 0) { %>
            <p class="no-result">😿 Sorry, no pet found. Try other filters.</p>
        <% } %>

        <!-- Pet Results -->
        <div class="pet-list">
            <% for (Map<String, Object> pet : pets) { %>
                <%@ include file="/WEB-INF/includes/pet-card.jspf" %>
            <% } %>
        </div>
    </section>

<%@ include file="/WEB-INF/includes/footer.jspf" %>
