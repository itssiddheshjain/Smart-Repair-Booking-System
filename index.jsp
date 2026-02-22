<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>SmartRepair - Home</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>

<!-- Navbar -->
<nav class="navbar">
    <a href="index.jsp" class="brand">Smart<span>Repair</span></a>
    <ul class="navbar-links">
        <li><a href="login.jsp">Login</a></li>
        <li><a href="register.jsp">Register</a></li>
        <li><a href="adminlogin.jsp">Admin</a></li>
    </ul>
</nav>

<!-- Hero Section -->
<div class="hero">
    <h1>Your Trusted<br><span>Repair & Service</span> Partner</h1>
    <p>Book repair services for all your devices online. Fast, easy, and reliable.</p>
    <div class="hero-buttons">
        <a href="register.jsp" class="btn btn-primary" style="width:auto;">Get Started</a>
        <a href="login.jsp" class="btn btn-secondary">Login</a>
    </div>
</div>

<!-- Features -->
<div class="features">
    <div class="feature-card">
        <div class="icon">📱</div>
        <h4>All Devices</h4>
        <p>Mobile, Laptop, TV, AC and more — we fix everything.</p>
    </div>
    <div class="feature-card">
        <div class="icon">📋</div>
        <h4>Easy Booking</h4>
        <p>Book your repair request online in just a few clicks.</p>
    </div>
    <div class="feature-card">
        <div class="icon">🔔</div>
        <h4>Live Status</h4>
        <p>Track the status of your repair — Pending, In Progress, Completed.</p>
    </div>
    <div class="feature-card">
        <div class="icon">🧾</div>
        <h4>Clear Billing</h4>
        <p>Get a detailed bill with service charges after repair.</p>
    </div>
</div>

</body>
</html>
