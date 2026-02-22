<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>SmartRepair - Login</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>

<!-- Navbar -->
<nav class="navbar">
    <a href="index.jsp" class="brand">Smart<span>Repair</span></a>
    <ul class="navbar-links">
        <li><a href="index.jsp">Home</a></li>
        <li><a href="register.jsp">Register</a></li>
    </ul>
</nav>

<div class="page-wrapper">
<div class="card">
    <h2>User Login</h2>

    <%
        String msg = "";
        String msgType = "";

        if ("POST".equals(request.getMethod())) {
            String email    = request.getParameter("email");
            String password = request.getParameter("password");

            if (email == null || email.trim().isEmpty() ||
                password == null || password.trim().isEmpty()) {
                msg = "Please enter email and password.";
                msgType = "error";
            } else {
                Connection con = null;
                PreparedStatement ps = null;
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    con = DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/sid", "root", "1710");

                    ps = con.prepareStatement(
                        "SELECT userid, username FROM users WHERE email = ? AND password = ?");
                    ps.setString(1, email.trim());
                    ps.setString(2, password.trim());
                    ResultSet rs = ps.executeQuery();

                    if (rs.next()) {
                        session.setAttribute("userid", rs.getInt("userid"));
                        session.setAttribute("username", rs.getString("username"));
                        response.sendRedirect("dashboard.jsp");
                    } else {
                        msg = "Invalid email or password.";
                        msgType = "error";
                    }
                    rs.close();
                } catch (Exception e) {
                    msg = "Error: " + e.getMessage();
                    msgType = "error";
                } finally {
                    if (ps != null) try { ps.close(); } catch(Exception e) {}
                    if (con != null) try { con.close(); } catch(Exception e) {}
                }
            }
        }
    %>

    <% if (!msg.isEmpty()) { %>
        <div class="alert alert-<%= msgType %>"><%= msg %></div>
    <% } %>

    <form method="post" action="login.jsp">
        <div class="form-group">
            <label>Email Address</label>
            <input type="email" name="email" placeholder="Enter your email" required>
        </div>
        <div class="form-group">
            <label>Password</label>
            <input type="password" name="password" placeholder="Enter your password" required>
        </div>
        <button type="submit" class="btn btn-primary">Login</button>
    </form>

    <div class="link-text">
        Don't have an account? <a href="register.jsp">Register here</a>
    </div>
</div>
</div>

</body>
</html>
