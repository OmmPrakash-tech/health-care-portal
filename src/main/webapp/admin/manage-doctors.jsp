<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.*,jakarta.servlet.*,java.sql.*,java.util.*" %>
<%@ page import="com.healthcare.config.DBUtil" %>

<%
    if (session == null || !"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Manage Doctors | Admin Panel</title>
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
        }

        h2 {
            color: #00d4ff;
            margin-bottom: 20px;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            background: #161b22;
            border-radius: 10px;
            overflow: hidden;
        }

        th, td {
            padding: 12px 15px;
            text-align: left;
        }

        th {
            background: #00d4ff;
            color: #0d1117;
            font-weight: bold;
        }

        tr:nth-child(even) {
            background-color: #1e232a;
        }

        tr:hover {
            background-color: #222b36;
        }

        .status.active {
            color: #00ff88;
            font-weight: bold;
        }

        .status.inactive {
            color: #ff4757;
            font-weight: bold;
        }

        .actions a {
            color: #00d4ff;
            text-decoration: none;
            margin-right: 10px;
            font-weight: 500;
        }

        .actions a:hover {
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

        .back-link {
            display: inline-block;
            margin-top: 20px;
            color: #00d4ff;
            text-decoration: none;
        }

        .back-link:hover {
            color: #0096c7;
        }
    </style>
</head>
<body>

<header>
    <h1>Admin Panel - Manage Doctors</h1>
    <div>
        <a href="admin-dashboard.jsp">Dashboard</a>
        <a href="<%= request.getContextPath() %>/LogoutServlet">Logout</a>
    </div>
</header>

<main>
    <h2>All Registered Doctors</h2>

    <table>
        <tr>
            <th>ID</th>
            <th>Name</th>
            <th>Email</th>
            <th>Specialization</th>
            <th>Status</th>
            <th>Actions</th>
        </tr>

        <%
            try (Connection con = DBUtil.getConnection()) {
                String sql = "SELECT id, name, email, specialization, is_active FROM doctors";
                PreparedStatement ps = con.prepareStatement(sql);
                ResultSet rs = ps.executeQuery();

                boolean hasData = false;
                while (rs.next()) {
                    hasData = true;
                    int id = rs.getInt("id");
                    String name = rs.getString("name");
                    String email = rs.getString("email");
                    String specialization = rs.getString("specialization");
                    boolean isActive = rs.getBoolean("is_active");
        %>
        <tr>
            <td><%= id %></td>
            <td><%= name %></td>
            <td><%= email %></td>
            <td><%= specialization %></td>
            <td>
                <span class="status <%= isActive ? "active" : "inactive" %>">
                    <%= isActive ? "Active" : "Inactive" %>
                </span>
            </td>
            <td class="actions">
                <a href="<%= request.getContextPath() %>/ToggleDoctorStatusServlet?id=<%= id %>">Toggle</a>
                <a href="<%= request.getContextPath() %>/EditDoctorServlet?id=<%= id %>">Edit</a>
            </td>
        </tr>
        <%
                }

                if (!hasData) {
        %>
        <tr>
            <td colspan="6" style="text-align:center; color:#aaa;">No doctors found.</td>
        </tr>
        <%
                }

            } catch (Exception e) {
                e.printStackTrace();
        %>
        <tr>
            <td colspan="6" style="color:red; text-align:center;">Error loading doctor data!</td>
        </tr>
        <%
            }
        %>
    </table>

    <a class="back-link" href="admin-dashboard.jsp">← Back to Dashboard</a>
</main>

<footer>
    &copy; 2025 Healthcare Portal | Designed for seamless hospital management
</footer>

</body>
</html>
