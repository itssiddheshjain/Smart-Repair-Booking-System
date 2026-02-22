<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>SmartRepair - Admin Login</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>

<!-- Navbar -->
<nav class="navbar">
    <a href="index.jsp" class="brand">Smart<span>Repair</span></a>
    <ul class="navbar-links">
        <li><a href="index.jsp">Home</a></li>
        <li><a href="login.jsp">User Login</a></li>
    </ul>
</nav>

<div class="page-wrapper">
<div class="card">
    <h2>Admin Login</h2>

    <%
        String msg = "";
        String msgType = "";

        if ("POST".equals(request.getMethod())) {
            String adminUser = request.getParameter("adminuser");
            String adminPass = request.getParameter("adminpass");

            // Hardcoded admin credentials
            if ("admin".equals(adminUser) && "admin123".equals(adminPass)) {
                session.setAttribute("adminlogged", "yes");
                session.setAttribute("adminuser", "admin");
                response.sendRedirect("adminpanel.jsp");
            } else {
                msg = "Invalid admin credentials.";
                msgType = "error";
            }
        }
    %>

    <% if (!msg.isEmpty()) { %>
        <div class="alert alert-<%= msgType %>"><%= msg %></div>
    <% } %>

    <form method="post" action="adminlogin.jsp">
        <div class="form-group">
            <label>Admin Username</label>
            <input type="text" name="adminuser" placeholder="Enter admin username" required>
        </div>
        <div class="form-group">
            <label>Admin Password</label>
            <input type="password" name="adminpass" placeholder="Enter admin password" required>
        </div>
        <button type="submit" class="btn btn-primary">Login as Admin</button>
    </form>

    <div class="link-text">
        Default: <strong>admin</strong> / <strong>admin123</strong>
    </div>
</div>
</div>

</body>
</html>
