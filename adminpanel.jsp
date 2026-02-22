<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>SmartRepair - Admin Panel</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>

<%
    // Admin session check
    String adminlogged = (String) session.getAttribute("adminlogged");
    if (!"yes".equals(adminlogged)) {
        response.sendRedirect("adminlogin.jsp");
        return;
    }
%>

<!-- Navbar -->
<nav class="navbar">
    <a href="adminpanel.jsp" class="brand">Smart<span>Repair</span> <span class="admin-badge">ADMIN</span></a>
    <ul class="navbar-links">
        <li><a href="bill.jsp">Generate Bill</a></li>
        <li><a href="logout.jsp">Logout</a></li>
    </ul>
</nav>

<div class="page-content">
<div class="table-wrapper">
    <h2>All Repair Requests</h2>

    <%
        // Handle status update
        String updateMsg = "";
        String updateMsgType = "";

        if ("POST".equals(request.getMethod())) {
            String requestidStr = request.getParameter("requestid");
            String newStatus    = request.getParameter("status");

            if (requestidStr != null && newStatus != null && !newStatus.trim().isEmpty()) {
                Connection upCon = null;
                PreparedStatement upPs = null;
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    upCon = DriverManager.getConnection(
                        "jdbc:mysql://localhost:3306/sid", "root", "1710");

                    upPs = upCon.prepareStatement(
                        "UPDATE repair_request SET status = ? WHERE requestid = ?");
                    upPs.setString(1, newStatus.trim());
                    upPs.setInt(2, Integer.parseInt(requestidStr));
                    int rows = upPs.executeUpdate();

                    if (rows > 0) {
                        updateMsg = "Status updated successfully!";
                        updateMsgType = "success";
                    } else {
                        updateMsg = "Update failed. Request not found.";
                        updateMsgType = "error";
                    }
                } catch (Exception e) {
                    updateMsg = "Error: " + e.getMessage();
                    updateMsgType = "error";
                } finally {
                    if (upPs != null) try { upPs.close(); } catch(Exception e) {}
                    if (upCon != null) try { upCon.close(); } catch(Exception e) {}
                }
            }
        }
    %>

    <% if (!updateMsg.isEmpty()) { %>
        <div class="alert alert-<%= updateMsgType %>" style="margin-bottom:16px;"><%= updateMsg %></div>
    <% } %>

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
                "SELECT rr.requestid, u.username, u.email, rr.devicetype, rr.problem, " +
                "rr.requestdate, rr.status, rr.budget " +
                "FROM repair_request rr " +
                "JOIN users u ON rr.userid = u.userid " +
                "ORDER BY rr.requestdate DESC");
            rs = ps.executeQuery();
    %>

    <table>
        <thead>
            <tr>
                <th>#ID</th>
                <th>Customer</th>
                <th>Device</th>
                <th>Problem</th>
                <th>Date</th>
                <th>Customer Budget</th>
                <th>Status</th>
                <th>Action</th>
            </tr>
        </thead>
        <tbody>
        <%
            while (rs.next()) {
                hasRows = true;
                String status = rs.getString("status");
                String badgeClass = "status-pending";
                if ("In Progress".equals(status)) badgeClass = "status-inprogress";
                else if ("Completed".equals(status)) badgeClass = "status-completed";
                int reqId = rs.getInt("requestid");
        %>
            <tr>
                <td><strong>#<%= reqId %></strong></td>
                <td>
                    <%= rs.getString("username") %><br>
                    <small style="color:#888;"><%= rs.getString("email") %></small>
                </td>
                <td><%= rs.getString("devicetype") %></td>
                <td><%= rs.getString("problem") %></td>
                <td><%= rs.getString("requestdate") %></td>
                <td>₹<%= String.format("%.2f", rs.getDouble("budget")) %></td>
                <td><span class="status-badge <%= badgeClass %>"><%= status %></span></td>
                <td>
                    <form method="post" action="adminpanel.jsp" style="display:flex; gap:6px; align-items:center;">
                        <input type="hidden" name="requestid" value="<%= reqId %>">
                        <select name="status" class="status-select">
                            <option value="Pending"     <%= "Pending".equals(status)     ? "selected" : "" %>>Pending</option>
                            <option value="In Progress" <%= "In Progress".equals(status) ? "selected" : "" %>>In Progress</option>
                            <option value="Completed"   <%= "Completed".equals(status)   ? "selected" : "" %>>Completed</option>
                        </select>
                        <button type="submit" class="btn btn-success btn-sm">Update</button>
                    </form>
                </td>
            </tr>
        <%  } %>
        </tbody>
    </table>

    <%
            if (!hasRows) {
    %>
        <p style="text-align:center; color:#888; padding:30px;">No repair requests found.</p>
    <%
            }
        } catch (Exception e) {
            errorMsg = "Error loading data: " + e.getMessage();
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
        <a href="bill.jsp" class="btn btn-secondary btn-sm">🧾 Generate Bill</a>
    </div>
</div>
</div>

</body>
</html>
