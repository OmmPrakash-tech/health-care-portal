<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.healthcare.config.DBUtil" %>

<%
    // Check if session exists and role is doctor
    if (session == null || !"doctor".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // Get doctor ID from session (userId for doctors)
    Integer doctorIdObj = (Integer) session.getAttribute("userId");
    if (doctorIdObj == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    int doctorId = doctorIdObj.intValue();
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Doctor Reports</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dark-theme.css"/>
    <style>
        body { font-family: "Poppins", sans-serif; color: #e6e6e6; background: #0d1117; padding: 20px; }
        h2 { color: #00d4ff; text-align: center; margin-bottom: 20px; }
        table { width: 100%; border-collapse: collapse; background: #161b22; border-radius: 12px; overflow: hidden; }
        th, td { padding: 12px 15px; text-align: left; border-bottom: 1px solid #222; }
        th { background: #00d4ff; color: #0d1117; }
        tr:hover { background: #1f2733; }
        a.back { display: inline-block; margin-top: 20px; background: #00d4ff; color: #0d1117; padding: 10px 18px; border-radius: 8px; text-decoration: none; transition: 0.3s; }
        a.back:hover { background: #00a8cc; box-shadow: 0 0 10px #00d4ff; }
    </style>
</head>
<body>

<h2>Completed Appointments Reports</h2>

<table>
    <tr>
        <th>Patient Name</th>
        <th>Slot Date</th>
        <th>Time</th>
        <th>Notes</th>
        <th>Booking Date</th>
    </tr>

<%
    try (Connection conn = DBUtil.getConnection()) {
        // Make sure the column names match your database
        String sql = "SELECT u.name AS patient_name, s.slot_date, s.start_time, s.end_time, b.notes, b.booking_time "
                   + "FROM bookings b "
                   + "JOIN users u ON b.user_id = u.id "
                   + "JOIN slots s ON b.slot_id = s.id "
                   + "WHERE b.doctor_id = ? AND b.status = 'COMPLETED' "
                   + "ORDER BY s.slot_date DESC";

        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, doctorId);
        ResultSet rs = ps.executeQuery();

        boolean hasRecords = false;
        while (rs.next()) {
            hasRecords = true;
%>
    <tr>
        <td><%= rs.getString("patient_name") %></td>
        <td><%= rs.getDate("slot_date") %></td>
        <td><%= rs.getTime("start_time") %> - <%= rs.getTime("end_time") %></td>
        <td><%= rs.getString("notes") == null ? "—" : rs.getString("notes") %></td>
        <td><%= rs.getTimestamp("booking_time") %></td>
    </tr>
<%
        }
        if (!hasRecords) {
%>
    <tr><td colspan="5" style="text-align:center;">No completed appointments found.</td></tr>
<%
        }
    } catch (Exception e) {
        e.printStackTrace();
%>
    <tr><td colspan="5" style="text-align:center;">Error loading reports.</td></tr>
<%
    }
%>
</table>

<center><a class="back" href="<%= request.getContextPath() %>/doctor/doctor-dashboard.jsp">⬅ Back to Dashboard</a></center>

</body>
</html>
