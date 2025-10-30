<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.healthcare.config.DBUtil" %>
<%
    // --- SESSION CHECK ---
    if(session == null || !"doctor".equals(session.getAttribute("role")) || session.getAttribute("userId") == null){
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    int doctorId = (Integer) session.getAttribute("userId");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Doctor - View Appointments</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dark-theme.css"/>
    <style>
        body{font-family:"Poppins",sans-serif;color:#e6e6e6;background:#0d1117;padding:20px;}
        h2{color:#00d4ff;text-align:center;margin-bottom:20px;}
        table{width:100%;border-collapse:collapse;background:#161b22;border-radius:12px;overflow:hidden;}
        th, td{padding:12px 15px;text-align:left;border-bottom:1px solid #222;}
        th{background:#00d4ff;color:#0d1117;}
        tr:hover{background:#1f2733;}
        .status-booked{color:#00ff99;}
        .status-completed{color:#ffd700;}
        .status-cancelled{color:#ff4d4d;}
        button, a.pdf-btn{padding:6px 12px;border:none;border-radius:5px;text-decoration:none;color:#000;background:#00d4ff;cursor:pointer;}
        button:hover, a.pdf-btn:hover{background:#00a8cc;}
        form{display:inline;}
        .back{display:inline-block;margin-top:20px;background:#00d4ff;color:#0d1117;padding:10px 18px;border-radius:8px;text-decoration:none;}
        .back:hover{background:#00a8cc;}
    </style>
</head>
<body>
<h2>Your Appointments</h2>

<table>
    <tr>
        <th>Patient Name</th>
        <th>Slot Date</th>
        <th>Time</th>
        <th>Status</th>
        <th>Notes</th>
        <th>Actions</th>
    </tr>
<%
    try(Connection con = DBUtil.getConnection()){
        String sql = "SELECT b.id AS booking_id, u.name AS patient_name, s.slot_date, s.start_time, s.end_time, " +
                     "b.status, b.notes, p.id AS presc_id " +
                     "FROM bookings b " +
                     "JOIN users u ON b.user_id = u.id " +
                     "JOIN slots s ON b.slot_id = s.id " +
                     "LEFT JOIN visits v ON v.booking_id = b.id " +
                     "LEFT JOIN prescriptions p ON p.visit_id = v.id " +
                     "WHERE b.doctor_id=? ORDER BY s.slot_date DESC, s.start_time ASC";

        PreparedStatement ps = con.prepareStatement(sql);
        ps.setInt(1, doctorId);
        ResultSet rs = ps.executeQuery();

        while(rs.next()){
            int bookingId = rs.getInt("booking_id");
            String status = rs.getString("status");
            String prescId = rs.getString("presc_id");
%>
    <tr>
        <td><%= rs.getString("patient_name") %></td>
        <td><%= rs.getDate("slot_date") %></td>
        <td><%= rs.getTime("start_time") %> - <%= rs.getTime("end_time") %></td>
        <td class="status-<%= status.toLowerCase() %>"><%= status %></td>
        <td><%= rs.getString("notes")==null?"—":rs.getString("notes") %></td>
        <td>
            <%-- Complete Visit Form (shows only if status is BOOKED) --%>
            <%
                if("BOOKED".equals(status)){
            %>
            <form action="<%=request.getContextPath()%>/doctor/CompleteVisitServlet" method="post">
                <input type="hidden" name="booking_id" value="<%= bookingId %>"/>
                <input type="text" name="symptoms" placeholder="Symptoms" required/>
                <input type="text" name="diagnosis" placeholder="Diagnosis" required/>
                <input type="text" name="medicines" placeholder="Medicines" required/>
                <input type="text" name="instructions" placeholder="Instructions"/>
                <button type="submit">Complete</button>
            </form>
            <% } %>

            <%-- PDF download link if prescription exists --%>
            <%
                if(prescId != null){
            %>
                <a class="pdf-btn" href="<%=request.getContextPath()%>/DownloadPrescriptionServlet?id=<%=prescId%>" target="_blank">Download PDF</a>
            <% } %>
        </td>
    </tr>
<%
        }
    }catch(Exception e){
        e.printStackTrace();
%>
    <tr><td colspan="6">Error loading appointments.</td></tr>
<%
    }
%>
</table>

<center><a class="back" href="<%=request.getContextPath()%>/doctor/doctor-dashboard.jsp">⬅ Back to Dashboard</a></center>

</body>
</html>
