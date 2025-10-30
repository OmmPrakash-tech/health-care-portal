<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    if (session == null || !"doctor".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    String bookingIdParam = request.getParameter("booking_id");
    if (bookingIdParam == null) {
        response.sendRedirect(request.getContextPath() + "/doctor/view-appointments.jsp");
        return;
    }
    int bookingId = Integer.parseInt(bookingIdParam);
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Complete Visit</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/dark-theme.css"/>
<style>
body { font-family:Poppins,sans-serif; background:#0d1117; color:#fff; padding:40px; }
form { max-width:600px; margin:auto; background:#161b22; padding:30px; border-radius:12px; }
input,textarea { width:100%; padding:12px; margin:8px 0; border-radius:6px; border:none; }
button { padding:12px 20px; border:none; border-radius:6px; background:#00d4ff; color:#000; cursor:pointer; }
button:hover { background:#00a8cc; }
</style>
</head>
<body>

<h2>Complete Visit</h2>
<form action="CompleteVisitServlet" method="post">
    <input type="hidden" name="booking_id" value="<%= bookingId %>">
    <label>Symptoms:</label>
    <textarea name="symptoms" required></textarea>

    <label>Diagnosis:</label>
    <textarea name="diagnosis" required></textarea>

    <label>Doctor Notes:</label>
    <textarea name="doctor_notes"></textarea>

    <label>Prescription:</label>
    <textarea name="prescription_text" placeholder="Enter medicines and instructions" required></textarea>

    <button type="submit">Complete Visit & Generate PDF</button>
</form>

</body>
</html>
