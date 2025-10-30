<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.*,jakarta.servlet.*,java.sql.*" %>
<%@ page import="com.healthcare.config.DBUtil" %>

<%
    if (session == null || !"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String idStr = request.getParameter("id");
    if (idStr == null || idStr.trim().isEmpty()) {
        response.sendRedirect(request.getContextPath() + "/admin/manage-patients.jsp?error=Invalid+Patient+ID");
        return;
    }

    int patientId = Integer.parseInt(idStr);

    String name = "", email = "", phone = "", dob = "", gender = "";
    try (Connection con = DBUtil.getConnection()) {
        PreparedStatement ps = con.prepareStatement("SELECT * FROM users WHERE id = ?");
        ps.setInt(1, patientId);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            name = rs.getString("name");
            email = rs.getString("email");
            phone = rs.getString("phone") != null ? rs.getString("phone") : "-";
            dob = rs.getDate("dob") != null ? rs.getDate("dob").toString() : "-";
            gender = rs.getString("gender") != null ? rs.getString("gender") : "-";
        } else {
            response.sendRedirect(request.getContextPath() + "/admin/manage-patients.jsp?error=Patient+not+found");
            return;
        }
    } catch (Exception e) {
        e.printStackTrace();
        response.sendRedirect(request.getContextPath() + "/admin/manage-patients.jsp?error=Database+Error");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>View Patient | Admin Panel</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dark-theme.css"/>
    <style>
        body {
            font-family: "Poppins", sans-serif;
            background: #0d1117;
            color: #e6e6e6;
            margin: 0;
            padding: 0;
        }

        header {
            background: #28293d;
            padding: 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        header h1 {
            color: #00d4ff;
            font-size: 22px;
        }

        header a {
            color: #0d1117;
            background: #00d4ff;
            padding: 8px 16px;
            border-radius: 5px;
            text-decoration: none;
            margin-left: 10px;
        }

        header a:hover {
            background: #0096c7;
        }

        main {
            padding: 30px;
            max-width: 700px;
            margin: 0 auto;
        }

        h2 {
            color: #00d4ff;
            margin-bottom: 25px;
            text-align: center;
        }

        .details-container {
            background: #161b22;
            padding: 30px;
            border-radius: 12px;
            box-shadow: 0 0 20px rgba(0,212,255,0.2);
        }

        .details-container p {
            font-size: 16px;
            margin-bottom: 15px;
        }

        .details-container span {
            color: #00d4ff;
            font-weight: bold;
        }

        .back-link {
            display: block;
            text-align: center;
            margin-top: 20px;
            color: #00d4ff;
            text-decoration: none;
        }

        .back-link:hover {
            color: #0096c7;
        }

        footer {
            background: #28293d;
            color: #a1a1a1;
            text-align: center;
            padding: 15px 0;
            margin-top: 40px;
            font-size: 14px;
        }
    </style>
</head>
<body>

<header>
    <h1>View Patient Details</h1>
    <div>
        <a href="<%= request.getContextPath() %>/admin/manage-patients.jsp">Back</a>
        <a href="<%= request.getContextPath() %>/LogoutServlet">Logout</a>
    </div>
</header>

<main>
    <h2>Patient Information</h2>
    <div class="details-container">
        <p><span>ID:</span> <%= patientId %></p>
        <p><span>Name:</span> <%= name %></p>
        <p><span>Email:</span> <%= email %></p>
        <p><span>Phone:</span> <%= phone %></p>
        <p><span>Date of Birth:</span> <%= dob %></p>
        <p><span>Gender:</span> <%= gender %></p>
    </div>

    <a class="back-link" href="<%= request.getContextPath() %>/admin/manage-patients.jsp">← Back to Manage Patients</a>
</main>

<footer>
    &copy; 2025 Healthcare Portal | Designed for seamless hospital management
</footer>

</body>
</html>
