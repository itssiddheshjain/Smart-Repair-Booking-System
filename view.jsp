<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>SmartRepair - My Requests</title>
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
        <li><a href="book.jsp">Book Repair</a></li>
        <li><a href="logout.jsp">Logout</a></li>
    </ul>
</nav>

<div class="page-content">
<div class="table-wrapper">
    <h2>My Repair Requests</h2>

    <%
        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        boolean hasRows = false;
        String errorMsg = "";

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/sid", "root", "1710");

            ps = con.prepareStatement(
                "SELECT requestid, devicetype, problem, requestdate, status, budget " +
                "FROM repair_request WHERE userid = ? ORDER BY requestdate DESC");
            ps.setInt(1, userid);
            rs = ps.executeQuery();
    %>

    <table>
        <thead>
            <tr>
                <th>#</th>
                <th>Device</th>
                <th>Problem</th>
                <th>Date</th>
                <th>My Budget</th>
                <th>Status</th>
            </tr>
        </thead>
        <tbody>
        <%
            int sno = 1;
            while (rs.next()) {
                hasRows = true;
                String status = rs.getString("status");
                String badgeClass = "status-pending";
                if ("In Progress".equals(status)) badgeClass = "status-inprogress";
                else if ("Completed".equals(status)) badgeClass = "status-completed";
        %>
            <tr>
                <td><%= sno++ %></td>
                <td><%= rs.getString("devicetype") %></td>
                <td><%= rs.getString("problem") %></td>
                <td><%= rs.getString("requestdate") %></td>
                <td>₹<%= String.format("%.2f", rs.getDouble("budget")) %></td>
                <td><span class="status-badge <%= badgeClass %>"><%= status %></span></td>
            </tr>
        <%  } %>
        </tbody>
    </table>

    <%
            if (!hasRows) {
    %>
        <p style="text-align:center; color:#888; padding:30px;">
            No repair requests found. <a href="book.jsp" style="color:#e94560;">Book one now!</a>
        </p>
    <%
            }
        } catch (Exception e) {
            errorMsg = "Error loading requests: " + e.getMessage();
        } finally {
            if (rs != null) try { rs.close(); } catch(Exception e) {}
            if (ps != null) try { ps.close(); } catch(Exception e) {}
            if (con != null) try { con.close(); } catch(Exception e) {}
        }
    %>

    <% if (!errorMsg.isEmpty()) { %>
        <div class="alert alert-error"><%= errorMsg %></div>
    <% } %>

    <div style="margin-top:20px;">
        <a href="book.jsp" class="btn btn-secondary btn-sm">+ New Booking</a>
    </div>
</div>
</div>

</body>
</html>
