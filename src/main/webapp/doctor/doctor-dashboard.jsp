<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.*,jakarta.servlet.*" %>

<%
    if (session == null || !"doctor".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Doctor Dashboard</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dark-theme.css"/>
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: "Poppins", sans-serif;
            background: radial-gradient(circle at top left, #0d1117, #161b22);
            color: #e6e6e6;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
        }
        header {
            background: rgba(30, 30, 45, 0.7);
            backdrop-filter: blur(10px);
            color: #00d4ff;
            padding: 15px 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 22px;
            border-bottom: 1px solid rgba(0, 212, 255, 0.3);
        }
        .header-buttons a {
            background: #00d4ff;
            color: #0d1117;
            padding: 8px 18px;
            margin-left: 10px;
            border-radius: 20px;
            font-weight: 500;
            text-decoration: none;
            transition: 0.3s;
        }
        .header-buttons a:hover {
            background: #00a8cc;
            box-shadow: 0 0 10px #00d4ff;
        }
        .cards {
            display: flex;
            justify-content: center;
            flex-wrap: wrap;
            gap: 35px;
            padding: 50px 20px;
            flex-grow: 1;
        }
        .card {
            background: rgba(40, 40, 65, 0.8);
            border-radius: 20px;
            padding: 35px;
            width: 300px;
            text-align: center;
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.4);
            transition: 0.3s;
        }
        .card:hover {
            transform: translateY(-10px) scale(1.03);
            box-shadow: 0 10px 30px rgba(0, 212, 255, 0.3);
        }
        .card h2 { color: #00d4ff; margin-bottom: 10px; }
        .card p { color: #bbb; margin-bottom: 18px; line-height: 1.5; }
        .card a {
            display: inline-block;
            border: 1px solid #00d4ff;
            color: #00d4ff;
            padding: 10px 18px;
            border-radius: 8px;
            text-decoration: none;
        }
        .card a:hover { background: #00d4ff; color: #0d1117; }
        footer {
            text-align: center;
            padding: 15px;
            background: rgba(20, 20, 35, 0.9);
            color: #888;
            font-size: 14px;
            border-top: 1px solid rgba(255, 255, 255, 0.05);
            margin-top: auto;
        }
    </style>
</head>
<body>

<header>
    <span>Welcome Dr. <%= session.getAttribute("userName") %></span>
    <div class="header-buttons">
        <a href="<%= request.getContextPath() %>/doctor/doctor-dashboard.jsp">Home</a>
        <a href="<%= request.getContextPath() %>/LogoutServlet">Logout</a>
    </div>
</header>

<div class="cards">
    <div class="card">
        <h2>View Appointments</h2>
        <p>See all your patient appointments and their details.</p>
        <a href="<%= request.getContextPath() %>/doctor/view-appointments.jsp">View</a>
    </div>

    <div class="card">
        <h2>Manage Slots</h2>
        <p>Add, edit, or delete your available time slots.</p>
        <a href="<%= request.getContextPath() %>/doctor/manage-slots.jsp">Manage</a>
    </div>

    <div class="card">
        <h2>Profile</h2>
        <p>Update your personal information and password.</p>
        <a href="<%= request.getContextPath() %>/doctor/doctor-profile.jsp">Edit</a>
    </div>

    <div class="card">
        <h2>Reports</h2>
        <p>Check your patient count, completed appointments, etc.</p>
        <a href="<%= request.getContextPath() %>/doctor/doctor-reports.jsp">View</a>
    </div>
</div>

<footer>
    &copy; 2025 Healthcare Portal | All rights reserved.
</footer>

</body>
</html>
