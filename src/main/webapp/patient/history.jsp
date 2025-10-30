<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.healthcare.config.DBUtil" %>

<%
    if(session == null || session.getAttribute("userId") == null){
        response.sendRedirect("login.jsp");
        return;
    }
    int userId = (int) session.getAttribute("userId");
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Medical History</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/dark-theme.css"/>
<style>
table { width:100%; border-collapse: collapse; background:#161b22; color:#e6e6e6; }
th, td { padding:12px; border-bottom:1px solid #222; text-align:left; }
th { background:#00d4ff; color:#0d1117; }
tr:hover { background:#1f2733; }
a.download { color:#00ff99; text-decoration:none; }
a.download:hover { text-decoration:underline; }
</style>
</head>
<body>
<h2>Your Medical History</h2>
<table>
<tr>
<th>Date</th>
<th>Doctor</th>
<th>Diagnosis</th>
<th>Prescription PDF</th>
</tr>

<%
    boolean hasData = false;
    try(Connection con = DBUtil.getConnection()){
        String sql = "SELECT v.visit_date, d.name AS doctor_name, v.diagnosis, p.pdf_path " +
                     "FROM visits v " +
                     "JOIN bookings b ON v.booking_id=b.id " +
                     "JOIN doctors d ON b.doctor_id=d.id " +
                     "LEFT JOIN prescriptions p ON v.id=p.visit_id " +
                     "WHERE b.user_id=? ORDER BY v.visit_date DESC";
        PreparedStatement ps = con.prepareStatement(sql);
        ps.setInt(1, userId);
        ResultSet rs = ps.executeQuery();

        while(rs.next()){
            hasData = true;
            String pdfPath = rs.getString("pdf_path");
%>
<tr>
<td><%= rs.getTimestamp("visit_date") %></td>
<td><%= rs.getString("doctor_name") %></td>
<td><%= rs.getString("diagnosis") != null ? rs.getString("diagnosis") : "-" %></td>
<td>
<%
if(pdfPath != null && !pdfPath.isEmpty()){
%>
<a class="download" href="<%= request.getContextPath() + "/" + pdfPath %>" target="_blank">Download PDF</a>
<%
}else{
%>-<%
}
%>
</td>
</tr>
<%
        }
        if(!hasData){
%>
<tr><td colspan="4">No medical history found.</td></tr>
<%
        }
    } catch(Exception e){ e.printStackTrace(); }
%>
</table>

<a href="patient-dashboard.jsp" style="color:#00d4ff;">⬅ Back to Dashboard</a>

</body>
</html>

