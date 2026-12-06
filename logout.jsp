<%
    // =========================================
    // logout.jsp - User ko logout karta hai
    // =========================================

    // Session ka saara data mita dena
    session.invalidate();

    // Home page pe wapas bhejna
    response.sendRedirect("index.jsp");
%>
