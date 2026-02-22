<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>SmartRepair - Book Repair</title>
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
        <li><a href="dashboard.jsp">Dashboard</a></li>
        <li><a href="view.jsp">My Requests</a></li>
        <li><a href="logout.jsp">Logout</a></li>
    </ul>
</nav>

<div class="page-wrapper">
<div class="card" style="max-width:520px;">
    <h2>Book a Repair</h2>

    <%
        String msg = "";
        String msgType = "";

        if ("POST".equals(request.getMethod())) {
            String devicetype = request.getParameter("devicetype");
            String problem    = request.getParameter("problem");
            String budget     = request.getParameter("budget");

            if (devicetype == null || devicetype.trim().isEmpty() ||
                problem == null || problem.trim().isEmpty() ||
                budget == null || budget.trim().isEmpty()) {

                msg = "All fields are required.";
                msgType = "error";

            } else {
                Connection con = null;
                PreparedStatement ps = null;
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    con = DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/sid", "root", "1710");

                    ps = con.prepareStatement(
                        "INSERT INTO repair_request (userid, devicetype, problem, requestdate, status, budget) " +
                        "VALUES (?, ?, ?, CURDATE(), 'Pending', ?)");
                    ps.setInt(1, userid);
                    ps.setString(2, devicetype.trim());
                    ps.setString(3, problem.trim());
                    ps.setDouble(4, Double.parseDouble(budget.trim()));

                    int rows = ps.executeUpdate();
                    if (rows > 0) {
                        msg = "Repair request booked successfully!";
                        msgType = "success";
                    } else {
                        msg = "Booking failed. Please try again.";
                        msgType = "error";
                    }
                } catch (NumberFormatException e) {
                    msg = "Please enter a valid budget amount.";
                    msgType = "error";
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
        <% if ("success".equals(msgType)) { %>
            <div style="text-align:center; margin-bottom:16px;">
                <a href="view.jsp" class="btn btn-secondary btn-sm">View My Requests</a>
            </div>
        <% } %>
    <% } %>

    <form method="post" action="book.jsp">
        <div class="form-group">
            <label>Device Type</label>
            <select name="devicetype" required>
                <option value="">-- Select Device --</option>
                <option value="Mobile Phone">Mobile Phone</option>
                <option value="Laptop">Laptop</option>
                <option value="Desktop PC">Desktop PC</option>
                <option value="Tablet">Tablet</option>
                <option value="Television">Television</option>
                <option value="Air Conditioner">Air Conditioner</option>
                <option value="Refrigerator">Refrigerator</option>
                <option value="Washing Machine">Washing Machine</option>
                <option value="Printer">Printer</option>
                <option value="Other">Other</option>
            </select>
        </div>
        <div class="form-group">
            <label>Problem Description</label>
            <textarea name="problem" placeholder="Describe the problem with your device..." required></textarea>
        </div>
        <div class="form-group">
            <label>Your Budget (₹)</label>
            <input type="number" name="budget" placeholder="e.g. 1000" min="0" step="0.01" required>
            <small style="color:#888; font-size:12px; margin-top:4px; display:block;">
                💡 Enter the maximum amount you are willing to spend on this repair.
            </small>
        </div>
        <button type="submit" class="btn btn-primary">Submit Request</button>
    </form>
</div>
</div>

</body>
</html>
