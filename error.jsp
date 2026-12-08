<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" import="java.util.*, pethome.*" %>
<%
    // =========================================
    // error.jsp - Galat link (404) ya server error (500) pe ye page dikhta hai
    // (web.xml mein set kiya hai)
    // =========================================
    Object codeObj = request.getAttribute("jakarta.servlet.error.status_code");
    int code = (codeObj instanceof Integer) ? (Integer) codeObj : 500;
    String pageTitle = (code == 404) ? "Page Not Found" : "Something Went Wrong";
%>
<%@ include file="/WEB-INF/includes/header.jspf" %>

    <div class="form-box" style="text-align:center;">
        <div style="font-size:60px;">😿</div>
        <% if (code == 404) { %>
            <h2>Page not found</h2>
            <p class="small-text">The page you are looking for does not exist.</p>
        <% } else { %>
            <h2>Something went wrong</h2>
            <p class="small-text">Please check that MySQL is running and try again.</p>
        <% } %>
        <p style="margin-top:20px;"><a href="index.jsp" class="btn">Go Home</a></p>
    </div>

<%@ include file="/WEB-INF/includes/footer.jspf" %>
