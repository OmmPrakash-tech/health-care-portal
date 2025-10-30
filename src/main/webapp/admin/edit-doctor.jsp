<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="jakarta.servlet.http.*,jakarta.servlet.*" %>

<%
    if (session == null || !"admin".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Edit Doctor | Admin Panel</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dark-theme.css"/>
    <style>
        body { font-family:"Poppins",sans-serif; background:#0d1117; color:#e6e6e6; margin:0; padding:0; }
        header { background:#28293d; padding:20px; display:flex; justify-content:space-between; align-items:center; }
        header h1 { color:#00d4ff; font-size:22px; }
        header a { color:#0d1117; background:#00d4ff; padding:8px 16px; border-radius:5px; text-decoration:none; margin-left:10px; transition:0.3s; }
        header a:hover { background:#0096c7; }
        main { padding:30px; max-width:700px; margin:0 auto; }
        h2 { color:#00d4ff; margin-bottom:25px; text-align:center; }
        .form-container { background:#161b22; padding:30px; border-radius:12px; box-shadow:0 0 20px rgba(0,212,255,0.2); }
        .form-container label { display:block; margin-bottom:8px; font-weight:500; color:#00d4ff; }
        .form-container input, .form-container select { width:100%; padding:12px; margin-bottom:20px; border-radius:8px; border:1px solid #444; background:#0d1117; color:#fff; }
        .form-container input:focus, .form-container select:focus { outline:none; border-color:#00d4ff; }
        .form-container button { background:#00d4ff; color:#0d1117; padding:12px 20px; border:none; border-radius:8px; cursor:pointer; font-weight:bold; transition:0.3s; width:100%; }
        .form-container button:hover { background:#0096c7; }
        .back-link { display:block; text-align:center; margin-top:20px; color:#00d4ff; text-decoration:none; transition:0.3s; }
        .back-link:hover { color:#0096c7; }
        footer { background:#28293d; color:#a1a1a1; text-align:center; padding:15px 0; margin-top:40px; font-size:14px; }
    </style>
</head>
<body>

<header>
    <h1>Edit Doctor</h1>
    <div>
        <a href="<%= request.getContextPath() %>/admin/manage-doctors.jsp">Back</a>
        <a href="<%= request.getContextPath() %>/LogoutServlet">Logout</a>
    </div>
</header>

<main>
    <h2>Edit Doctor Details</h2>

    <div class="form-container">
        <form action="<%= request.getContextPath() %>/UpdateDoctorServlet" method="post">
            <!-- Hidden field for doctor ID -->
            <input type="hidden" name="id" value="<%= request.getAttribute("id") != null ? request.getAttribute("id") : "" %>">

            <label for="name">Name</label>
            <input type="text" id="name" name="name" 
                   value="<%= request.getAttribute("name") != null ? request.getAttribute("name") : "" %>" required>

            <label for="email">Email</label>
            <input type="email" id="email" name="email" 
                   value="<%= request.getAttribute("email") != null ? request.getAttribute("email") : "" %>" required>

            <label for="specialization">Specialization</label>
            <input type="text" id="specialization" name="specialization" 
                   value="<%= request.getAttribute("specialization") != null ? request.getAttribute("specialization") : "" %>" required>

            <label for="isActive">Status</label>
            <select id="isActive" name="isActive" required>
                <option value="true" <%= (Boolean.TRUE.equals(request.getAttribute("isActive"))) ? "selected" : "" %>>Active</option>
                <option value="false" <%= (Boolean.FALSE.equals(request.getAttribute("isActive"))) ? "selected" : "" %>>Inactive</option>
            </select>

            <button type="submit">Update Doctor</button>
        </form>
    </div>

    <a class="back-link" href="<%= request.getContextPath() %>/admin/manage-doctors.jsp">← Back to Manage Doctors</a>
</main>

<footer>
    &copy; 2025 Healthcare Portal | Designed for seamless hospital management
</footer>

</body>
</html>
