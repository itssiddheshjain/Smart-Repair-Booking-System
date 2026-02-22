<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>SmartRepair - Register</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>

<!-- Navbar -->
<nav class="navbar">
    <a href="index.jsp" class="brand">Smart<span>Repair</span></a>
    <ul class="navbar-links">
        <li><a href="index.jsp">Home</a></li>
        <li><a href="login.jsp">Login</a></li>
    </ul>
</nav>

<div class="page-wrapper">
<div class="card">
    <h2>Create Account</h2>

    <%
        String msg = "";
        String msgType = "";

        if ("POST".equals(request.getMethod())) {
            String username = request.getParameter("username");
            String email    = request.getParameter("email");
            String password = request.getParameter("password");

            if (username == null || username.trim().isEmpty() ||
                email == null || email.trim().isEmpty() ||
                password == null || password.trim().isEmpty()) {

                msg = "All fields are required.";
                msgType = "error";

            } else {
                Connection con = null;
                PreparedStatement ps = null;
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    con = DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/sid", "root", "1710");

                    // Check if email already exists
                    PreparedStatement check = con.prepareStatement(
                        "SELECT userid FROM users WHERE email = ?");
                    check.setString(1, email.trim());
                    ResultSet rs = check.executeQuery();

                    if (rs.next()) {
                        msg = "Email already registered. Please login.";
                        msgType = "error";
                    } else {
                        ps = con.prepareStatement(
                            "INSERT INTO users (username, email, password) VALUES (?, ?, ?)");
                        ps.setString(1, username.trim());
                        ps.setString(2, email.trim());
                        ps.setString(3, password.trim());
                        int rows = ps.executeUpdate();

                        if (rows > 0) {
                            msg = "Registration successful! Please login.";
                            msgType = "success";
                        } else {
                            msg = "Registration failed. Try again.";
                            msgType = "error";
                        }
                    }
                    rs.close();
                    check.close();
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

    <form method="post" action="register.jsp">
        <div class="form-group">
            <label>Full Name</label>
            <input type="text" name="username" placeholder="Enter your name" required>
        </div>
        <div class="form-group">
            <label>Email Address</label>
            <input type="email" name="email" placeholder="Enter your email" required>
        </div>
        <div class="form-group">
            <label>Password</label>
            <input type="password" name="password" placeholder="Create a password" required>
        </div>
        <button type="submit" class="btn btn-primary">Register</button>
    </form>

    <div class="link-text">
        Already have an account? <a href="login.jsp">Login here</a>
    </div>
</div>
</div>

</body>
</html>
