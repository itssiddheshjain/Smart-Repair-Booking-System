<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>SmartRepair - Dashboard</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>

<%
    // Session check
    Integer userid = (Integer) session.getAttribute("userid");
    String username = (String) session.getAttribute("username");
    if (userid == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<!-- Navbar -->
<nav class="navbar">
    <a href="dashboard.jsp" class="brand">Smart<span>Repair</span></a>
    <ul class="navbar-links">
        <li><a href="book.jsp">Book Repair</a></li>
        <li><a href="view.jsp">My Requests</a></li>
        <li><a href="logout.jsp">Logout</a></li>
    </ul>
</nav>

<div class="page-content">
    <div class="dashboard-header">
        <h1>Welcome, <%= username %>! 👋</h1>
        <p>Manage your repair bookings from your dashboard.</p>
    </div>

    <div class="dashboard-cards">
        <a href="book.jsp" class="dash-card">
            <div class="icon">🔧</div>
            <h3>Book Repair</h3>
            <p>Submit a new repair request for your device.</p>
        </a>
        <a href="view.jsp" class="dash-card">
            <div class="icon">📋</div>
            <h3>My Requests</h3>
            <p>View all your repair requests and their status.</p>
        </a>
        <a href="logout.jsp" class="dash-card" style="border-top-color:#e74c3c;">
            <div class="icon">🚪</div>
            <h3>Logout</h3>
            <p>Safely logout from your account.</p>
        </a>
    </div>
</div>

</body>
</html>
