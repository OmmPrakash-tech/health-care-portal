<%@ page import="java.sql.*,com.healthcare.config.DBUtil" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    // Session & role check
    if (session == null || !"doctor".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // Use the correct session attribute (userId for doctors)
    Integer doctorIdObj = (Integer) session.getAttribute("userId");
    if (doctorIdObj == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    int doctorId = doctorIdObj.intValue();
%>

<html>
<head>
    <title>Manage Slots</title>
    <style>
        body { background:#0d1117; color:#fff; font-family:"Poppins",sans-serif; }
        table { width:80%; margin:50px auto; border-collapse:collapse; }
        th,td { padding:12px 15px; border-bottom:1px solid #444; text-align:center; }
        th { color:#00d4ff; }
        .form-container { width:80%; margin:20px auto; background:#161b22; padding:20px; border-radius:10px; }
        input,button { padding:10px; margin:5px; border-radius:5px; border:none; }
        button { background:#00d4ff; color:#000; cursor:pointer; }
        button:hover { background:#00a8cc; }
        .message { text-align:center; margin:10px; color:#00ff9f; }
        .error { color:#ff5757; }
    </style>
</head>
<body>
<h2 style="text-align:center;color:#00d4ff;margin-top:20px;">Manage Slots</h2>

<div class="form-container">
    <form action="AddSlotServlet" method="post">
        <input type="date" name="slot_date" required>
        <input type="time" name="start_time" required>
        <input type="time" name="end_time" required>
        <input type="number" name="max_capacity" placeholder="Capacity" value="1" min="1" required>
        <button type="submit">Add Slot</button>
    </form>
</div>

<%
    String successMsg = request.getParameter("success");
    String errorMsg = request.getParameter("error");
    if (successMsg != null) { %>
        <div class="message"><%= successMsg %></div>
<%  } 
    if (errorMsg != null) { %>
        <div class="message error"><%= errorMsg %></div>
<%  }
%>

<table>
    <tr>
        <th>Date</th>
        <th>Start</th>
        <th>End</th>
        <th>Capacity</th>
        <th>Action</th>
    </tr>
<%
    try(Connection con = DBUtil.getConnection()){
        PreparedStatement ps = con.prepareStatement("SELECT * FROM slots WHERE doctor_id=? ORDER BY slot_date DESC");
        ps.setInt(1, doctorId);
        ResultSet rs = ps.executeQuery();
        while(rs.next()){
%>
    <tr>
        <td><%= rs.getDate("slot_date") %></td>
        <td><%= rs.getTime("start_time") %></td>
        <td><%= rs.getTime("end_time") %></td>
        <td><%= rs.getInt("max_capacity") %></td>
        <td><a href="DeleteSlotServlet?id=<%= rs.getInt("id") %>" style="color:#ff5757;">Delete</a></td>
    </tr>
<%
        }
    }catch(Exception e){ e.printStackTrace(); }
%>
</table>
</body>
</html>
