<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" import="java.util.*, java.io.File, jakarta.servlet.http.Part, pethome.*" %>
<%
    // =========================================
    // post-pet.jsp - Foster naya pet post karta hai + apne posted pets dekh/delete kar sakta hai
    // Sirf Foster aur Admin ke liye
    // =========================================
    request.setCharacterEncoding("UTF-8");

    // 1. Login nahi hai -> login page pe bhejo
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    // Seeker hai -> is page pe aane ki permission nahi
    String myRole = (String) session.getAttribute("role");
    if (!myRole.equals("foster") && !myRole.equals("admin")) {
        out.print("Only Foster or Admin can post a pet. <a href='index.jsp'>Go Home</a>");
        return;
    }

    int userId = (Integer) session.getAttribute("userId");
    String error = "";
    String success = "";

    if ("POST".equals(request.getMethod())) {

        // ---------- A. Apna pet DELETE karna ----------
        if (request.getParameter("delete_id") != null) {
            int deleteId = Util.toInt(request.getParameter("delete_id"));
            // user_id bhi check karte hain taaki koi doosre ka pet delete na kar sake
            DB.update("DELETE FROM pets WHERE id = ? AND user_id = ?", deleteId, userId);
            success = "Pet post deleted.";
        }

        // ---------- B. Naya pet POST karna ----------
        else {
            String name     = Util.clean(request.getParameter("petName"));
            String type     = Util.clean(request.getParameter("type"));
            String breed    = Util.clean(request.getParameter("breed"));
            String age      = Util.clean(request.getParameter("age"));
            String ageGroup = Util.clean(request.getParameter("age_group"));
            String gender   = Util.clean(request.getParameter("gender"));
            String location = Util.clean(request.getParameter("location"));
            String about    = Util.clean(request.getParameter("about"));
            String photoName = "";   // photo nahi di to khaali rahega (card pe emoji dikhega)

            // Validation
            if (name.isEmpty() || age.isEmpty() || location.isEmpty()) {
                error = "Please fill Pet Name, Age and Location.";
            } else if (!Arrays.asList("Dog", "Cat", "Other").contains(type)) {
                error = "Please select pet type.";
            } else if (!Arrays.asList("baby", "young", "adult").contains(ageGroup)) {
                error = "Please select age group.";
            }

            // Photo upload (agar user ne photo choose ki hai)
            Part photo = request.getPart("photo");
            if (error.isEmpty() && photo != null && photo.getSize() > 0) {
                String fileName = photo.getSubmittedFileName();
                String ext = fileName.substring(fileName.lastIndexOf('.') + 1).toLowerCase();

                if (!Arrays.asList("jpg", "jpeg", "png", "gif", "webp").contains(ext)) {
                    error = "Only JPG, PNG, GIF or WEBP images are allowed.";
                } else if (photo.getSize() > 2 * 1024 * 1024) {
                    error = "Photo must be smaller than 2 MB.";
                } else {
                    // Har photo ko alag naam dena (time + random number), taaki naam same na ho
                    photoName = (System.currentTimeMillis() / 1000) + "_" + (1000 + new Random().nextInt(9000)) + "." + ext;
                    // Photo ko "uploads" folder mein save karna
                    String folder = application.getRealPath("/uploads");
                    photo.write(folder + File.separator + photoName);
                }
            }

            // Sab sahi hai to database mein INSERT karna
            if (error.isEmpty()) {
                DB.update("INSERT INTO pets (user_id, name, type, breed, age, age_group, gender, location, photo, about) " +
                          "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
                          userId, name, type, breed, age, ageGroup, gender, location, photoName, about);
                success = "Pet posted successfully! It is now visible on the Search page.";
            }
        }
    }

    // ---------- C. Is user ke posted pets lena ----------
    List<Map<String, Object>> myPets = DB.query("SELECT * FROM pets WHERE user_id = ? ORDER BY id DESC", userId);

    // Error aaya ho to bhara hua data form mein wapas dikhana
    Map<String, String> keep = new HashMap<>();
    if (!error.isEmpty()) {
        for (String f : new String[] {"petName", "type", "breed", "age", "age_group", "gender", "location", "about"}) {
            keep.put(f, Util.clean(request.getParameter(f)));
        }
    }

    String pageTitle = "Post a Pet";
%>
<%@ include file="/WEB-INF/includes/header.jspf" %>

    <div class="form-box">
        <h2>Post a Pet for Adoption</h2>

        <% if (!error.isEmpty()) { %>
            <p class="msg msg-error"><%= Util.safe(error) %></p>
        <% } %>
        <% if (!success.isEmpty()) { %>
            <p class="msg msg-success"><%= Util.safe(success) %></p>
        <% } %>

        <!-- enctype="multipart/form-data" photo upload ke liye zaroori hai -->
        <form action="post-pet.jsp" method="post" enctype="multipart/form-data">

            <label for="petName">Pet Name</label>
            <input type="text" id="petName" name="petName" value="<%= Util.safe(keep.get("petName")) %>" placeholder="Eg. Bruno" required>

            <label for="type">Pet Type</label>
            <select id="type" name="type" required>
                <option value="">-- Select --</option>
                <option value="Dog" <%= "Dog".equals(keep.get("type")) ? "selected" : "" %>>Dog</option>
                <option value="Cat" <%= "Cat".equals(keep.get("type")) ? "selected" : "" %>>Cat</option>
                <option value="Other" <%= "Other".equals(keep.get("type")) ? "selected" : "" %>>Other</option>
            </select>

            <label for="breed">Breed</label>
            <input type="text" id="breed" name="breed" value="<%= Util.safe(keep.get("breed")) %>" placeholder="Eg. Labrador">

            <label for="age">Age</label>
            <input type="text" id="age" name="age" value="<%= Util.safe(keep.get("age")) %>" placeholder="Eg. 2 Years or 6 Months" required>

            <label for="age_group">Age Group (used in search filter)</label>
            <select id="age_group" name="age_group" required>
                <option value="">-- Select --</option>
                <option value="baby" <%= "baby".equals(keep.get("age_group")) ? "selected" : "" %>>Below 1 Year</option>
                <option value="young" <%= "young".equals(keep.get("age_group")) ? "selected" : "" %>>1 - 3 Years</option>
                <option value="adult" <%= "adult".equals(keep.get("age_group")) ? "selected" : "" %>>Above 3 Years</option>
            </select>

            <label for="gender">Gender</label>
            <select id="gender" name="gender">
                <option value="Male" <%= "Male".equals(keep.get("gender")) ? "selected" : "" %>>Male</option>
                <option value="Female" <%= "Female".equals(keep.get("gender")) ? "selected" : "" %>>Female</option>
            </select>

            <label for="location">Location (City)</label>
            <input type="text" id="location" name="location" value="<%= Util.safe(keep.get("location")) %>" placeholder="Eg. Delhi" required>

            <label for="photo">Pet Photo (optional)</label>
            <input type="file" id="photo" name="photo" accept="image/*">

            <label for="about">About the Pet</label>
            <textarea id="about" name="about" rows="4" placeholder="Write something about the pet"><%= Util.safe(keep.get("about")) %></textarea>

            <button type="submit" class="btn">Post Pet</button>
        </form>
    </div>

    <!-- Is foster ke apne posted pets -->
    <section class="section">
        <h2>My Posted Pets</h2>
        <% if (myPets.isEmpty()) { %>
            <p class="no-result">You have not posted any pet yet.</p>
        <% } else { %>
            <table class="data-table">
                <tr>
                    <th>Name</th><th>Type</th><th>Age</th><th>Location</th><th>Action</th>
                </tr>
                <% for (Map<String, Object> p : myPets) { %>
                    <tr>
                        <td><a href="pet.jsp?id=<%= p.get("id") %>"><%= Util.safe(p.get("name")) %></a></td>
                        <td><%= Util.safe(p.get("type")) %></td>
                        <td><%= Util.safe(p.get("age")) %></td>
                        <td><%= Util.safe(p.get("location")) %></td>
                        <td>
                            <form method="post" action="post-pet.jsp" onsubmit="return confirm('Delete this pet?');">
                                <input type="hidden" name="delete_id" value="<%= p.get("id") %>">
                                <button type="submit" class="btn btn-small btn-danger">Delete</button>
                            </form>
                        </td>
                    </tr>
                <% } %>
            </table>
        <% } %>
    </section>

<%@ include file="/WEB-INF/includes/footer.jspf" %>
