<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>SmartRepair - Generate Bill</title>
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
        <li><a href="adminpanel.jsp">Admin Panel</a></li>
        <li><a href="logout.jsp">Logout</a></li>
    </ul>
</nav>

<div class="page-content">

<%
    String billMsg     = "";
    String billMsgType = "";
    String billResultHtml = "";

    // Handle bill generation (POST)
    if ("POST".equals(request.getMethod())) {
        String requestidStr   = request.getParameter("requestid");
        String actualChargeStr = request.getParameter("actualcharge");

        if (requestidStr == null || requestidStr.trim().isEmpty() ||
            actualChargeStr == null || actualChargeStr.trim().isEmpty()) {

            billMsg     = "Please fill in all fields.";
            billMsgType = "error";

        } else {
            Connection con = null;
            PreparedStatement ps = null;
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                con = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/sid", "root", "1710");

                int    requestId   = Integer.parseInt(requestidStr.trim());
                double actualCharge = Double.parseDouble(actualChargeStr.trim());

                // Total = actual charge (admin can add tax/parts here in future)
                double totalAmount = actualCharge;

                // Fetch repair request + customer info
                PreparedStatement getReq = con.prepareStatement(
                    "SELECT rr.budget, rr.devicetype, rr.requestdate, rr.status, " +
                    "u.username, u.email " +
                    "FROM repair_request rr " +
                    "JOIN users u ON rr.userid = u.userid " +
                    "WHERE rr.requestid = ?");
                getReq.setInt(1, requestId);
                ResultSet rs = getReq.executeQuery();

                if (rs.next()) {
                    double custBudget = rs.getDouble("budget");
                    String custName   = rs.getString("username");
                    String custEmail  = rs.getString("email");
                    String deviceType = rs.getString("devicetype");
                    String reqDate    = rs.getString("requestdate");
                    String status     = rs.getString("status");

                    // Check if bill already exists
                    PreparedStatement checkBill = con.prepareStatement(
                        "SELECT billid FROM bill WHERE requestid = ?");
                    checkBill.setInt(1, requestId);
                    ResultSet brS = checkBill.executeQuery();

                    if (brS.next()) {
                        // Update existing bill
                        PreparedStatement updateBill = con.prepareStatement(
                            "UPDATE bill SET actualcharge = ?, totalamount = ? WHERE requestid = ?");
                        updateBill.setDouble(1, actualCharge);
                        updateBill.setDouble(2, totalAmount);
                        updateBill.setInt(3, requestId);
                        updateBill.executeUpdate();
                        updateBill.close();
                        billMsg = "Bill updated successfully!";
                    } else {
                        // Insert new bill
                        ps = con.prepareStatement(
                            "INSERT INTO bill (requestid, actualcharge, totalamount) VALUES (?, ?, ?)");
                        ps.setInt(1, requestId);
                        ps.setDouble(2, actualCharge);
                        ps.setDouble(3, totalAmount);
                        ps.executeUpdate();
                        billMsg = "Bill generated successfully!";
                    }
                    billMsgType = "success";
                    brS.close();
                    checkBill.close();

                    // Build receipt HTML
                    String badgeClass = "status-pending";
                    if ("In Progress".equals(status)) badgeClass = "status-inprogress";
                    else if ("Completed".equals(status))  badgeClass = "status-completed";

                    // Check if charge exceeds budget — warn admin
                    String budgetNote = "";
                    if (actualCharge > custBudget) {
                        budgetNote = "<div class='alert alert-error' style='margin-top:12px;'>" +
                            "⚠️ Note: Actual charge (₹" + String.format("%.2f", actualCharge) +
                            ") exceeds customer budget (₹" + String.format("%.2f", custBudget) + "). " +
                            "Please inform the customer before proceeding.</div>";
                    }

                    billResultHtml =
                        "<div class='bill-card' style='margin-top:30px;'>" +
                        "<h2>🧾 Bill Receipt</h2>" +
                        "<div class='bill-row'><span>Request ID</span><span>#" + requestId + "</span></div>" +
                        "<div class='bill-row'><span>Customer</span><span>" + custName + " (" + custEmail + ")</span></div>" +
                        "<div class='bill-row'><span>Device</span><span>" + deviceType + "</span></div>" +
                        "<div class='bill-row'><span>Request Date</span><span>" + reqDate + "</span></div>" +
                        "<div class='bill-row'><span>Status</span><span><span class='status-badge " + badgeClass + "'>" + status + "</span></span></div>" +
                        "<div class='bill-row'><span>Customer Budget</span><span style='color:#888;'>₹" + String.format("%.2f", custBudget) + "</span></div>" +
                        "<div class='bill-row'><span>Actual Repair Charge</span><span>₹" + String.format("%.2f", actualCharge) + "</span></div>" +
                        "<div class='bill-row total'><span>Total Amount</span><span>₹" + String.format("%.2f", totalAmount) + "</span></div>" +
                        "</div>" + budgetNote;

                } else {
                    billMsg     = "Request ID #" + requestId + " not found. Please check and try again.";
                    billMsgType = "error";
                }
                rs.close();
                getReq.close();

            } catch (NumberFormatException e) {
                billMsg     = "Please enter valid numeric values.";
                billMsgType = "error";
            } catch (Exception e) {
                billMsg     = "Error: " + e.getMessage();
                billMsgType = "error";
            } finally {
                if (ps != null)  try { ps.close();  } catch(Exception e) {}
                if (con != null) try { con.close(); } catch(Exception e) {}
            }
        }
    }
%>

<div style="max-width:720px; margin:0 auto; padding:40px 20px;">

    <!-- ── Bill Generation Form ── -->
    <div class="bill-card">
        <h2>Generate Bill</h2>
        <p style="text-align:center; color:#888; font-size:14px; margin-bottom:24px;">
            Enter the Request ID and the <strong>actual repair charge</strong>.<br>
            The customer's budget is shown for reference only.
        </p>

        <% if (!billMsg.isEmpty()) { %>
            <div class="alert alert-<%= billMsgType %>"><%= billMsg %></div>
        <% } %>

        <form method="post" action="bill.jsp">
            <div class="form-group">
                <label>Request ID</label>
                <input type="number" name="requestid" placeholder="Enter Repair Request ID" min="1" required>
            </div>
            <div class="form-group">
                <label>Actual Repair Charge (₹)</label>
                <input type="number" name="actualcharge" placeholder="e.g. 850" min="0" step="0.01" required>
                <small style="color:#888; font-size:12px; margin-top:4px; display:block;">
                    💡 Enter the real cost of parts + labour for this repair.
                </small>
            </div>
            <div style="display:flex; gap:12px; flex-wrap:wrap;">
                <button type="submit" class="btn btn-primary" style="flex:1;">Generate Bill</button>
                <a href="adminpanel.jsp" class="btn btn-secondary" style="flex:1; text-align:center; padding:12px;">← Back</a>
            </div>
        </form>
    </div>

    <!-- ── Bill Receipt (shown after submit) ── -->
    <%= billResultHtml %>

    <!-- ── All Bills Table ── -->
    <%
        Connection con2 = null;
        PreparedStatement ps2 = null;
        ResultSet rs2 = null;
        boolean hasBills = false;
        String errMsg2 = "";
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con2 = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/sid", "root", "1710");

            ps2 = con2.prepareStatement(
                "SELECT b.billid, b.requestid, u.username, rr.devicetype, " +
                "rr.budget, b.actualcharge, b.totalamount, rr.status " +
                "FROM bill b " +
                "JOIN repair_request rr ON b.requestid = rr.requestid " +
                "JOIN users u ON rr.userid = u.userid " +
                "ORDER BY b.billid DESC");
            rs2 = ps2.executeQuery();
    %>
    <div class="table-wrapper" style="margin-top:30px;">
        <h2>All Generated Bills</h2>
        <table>
            <thead>
                <tr>
                    <th>Bill ID</th>
                    <th>Req ID</th>
                    <th>Customer</th>
                    <th>Device</th>
                    <th>Customer Budget</th>
                    <th>Actual Charge</th>
                    <th>Total Amount</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
            <%
                while (rs2.next()) {
                    hasBills = true;
                    String sts = rs2.getString("status");
                    String bc  = "status-pending";
                    if ("In Progress".equals(sts)) bc = "status-inprogress";
                    else if ("Completed".equals(sts)) bc = "status-completed";

                    double custBudget2   = rs2.getDouble("budget");
                    double actualCharge2 = rs2.getDouble("actualcharge");
                    double total2        = rs2.getDouble("totalamount");
                    // Highlight row if actual charge exceeds budget
                    String rowStyle = (actualCharge2 > custBudget2)
                        ? "background:#fff5f5;" : "";
            %>
                    <tr <%= (actualCharge2 > custBudget2) ? "style='background:#fff5f5;'" : "" %>>
                    <td><%= rs2.getInt("billid") %></td>
                    <td>#<%= rs2.getInt("requestid") %></td>
                    <td><%= rs2.getString("username") %></td>
                    <td><%= rs2.getString("devicetype") %></td>
                    <td style="color:#888;">₹<%= String.format("%.2f", custBudget2) %></td>
                    <td>₹<%= String.format("%.2f", actualCharge2) %></td>
                    <td><strong style="color:#27ae60;">₹<%= String.format("%.2f", total2) %></strong></td>
                    <td><span class="status-badge <%= bc %>"><%= sts %></span></td>
                </tr>
            <%  } %>
            </tbody>
        </table>
        <% if (!hasBills) { %>
            <p style="text-align:center; color:#888; padding:24px;">No bills generated yet.</p>
        <% } %>
    </div>
    <%
        } catch (Exception e) {
            errMsg2 = "Error loading bills: " + e.getMessage();
        } finally {
            if (rs2 != null)  try { rs2.close();  } catch(Exception e) {}
            if (ps2 != null)  try { ps2.close();  } catch(Exception e) {}
            if (con2 != null) try { con2.close(); } catch(Exception e) {}
        }
    %>
    <% if (!errMsg2.isEmpty()) { %>
        <div class="alert alert-error" style="margin-top:16px;"><%= errMsg2 %></div>
    <% } %>

</div>
</div>

</body>
</html>
