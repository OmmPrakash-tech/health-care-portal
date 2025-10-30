<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*, com.healthcare.config.DBUtil" %>

<%
    if (session == null || !"doctor".equals(session.getAttribute("role"))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    int doctorId = (int) session.getAttribute("userId");
    String name = "", specialization = "", phone = "", bio = "";

    try (Connection con = DBUtil.getConnection()) {
        String sql = "SELECT name, specialization, phone, bio FROM doctors WHERE id=?";
        PreparedStatement ps = con.prepareStatement(sql);
        ps.setInt(1, doctorId);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            name = rs.getString("name");
            specialization = rs.getString("specialization");
            phone = rs.getString("phone");
            bio = rs.getString("bio");
        }
    } catch (Exception e) {
        e.printStackTrace();
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Doctor Profile</title>
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dark-theme.css"/>
  <style>
    body { font-family: "Poppins", sans-serif; background: #0d1117; color: #f0f0f0; margin: 0; padding: 0; }
    header { background: rgba(30,30,45,0.9); padding: 15px 40px; display: flex; justify-content: space-between; align-items: center; color: #00bcd4; border-bottom: 1px solid #00bcd4; }
    header a { color: #00bcd4; text-decoration: none; background: rgba(0,188,212,0.1); padding: 8px 16px; border-radius: 20px; }
    header a:hover { background: #00bcd4; color: #0d1117; }

    .profile-container { display: flex; justify-content: center; align-items: center; padding: 80px 20px; }
    .profile-card { background: #161b22; border-radius: 15px; padding: 40px; width: 100%; max-width: 600px; box-shadow: 0 0 15px rgba(0,0,0,0.5); }
    .profile-card h2 { color: #00bcd4; text-align: center; margin-bottom: 25px; }
    .profile-card label { display: block; margin-bottom: 8px; color: #9ca3af; }
    .profile-card input, .profile-card textarea { width: 100%; padding: 10px; border-radius: 8px; border: none; background: #0d1117; color: #fff; margin-bottom: 20px; border: 1px solid #2d3748; }
    .profile-card textarea { resize: none; height: 100px; }
    .profile-card button { width: 100%; padding: 12px; border: none; border-radius: 8px; background: #00bcd4; color: #fff; font-weight: 600; cursor: pointer; transition: 0.3s; }
    .profile-card button:hover { background: #0097a7; box-shadow: 0 0 10px #00bcd4; }

    footer { text-align: center; padding: 20px; background: #111; color: #888; border-top: 1px solid rgba(255,255,255,0.05); margin-top: 50px; }
  </style>
</head>

<body>
  <header>
    <h2>Doctor Profile</h2>
    <div>
      <a href="<%= request.getContextPath() %>/doctor/doctor-dashboard.jsp">🏠 Dashboard</a>
      <a href="<%= request.getContextPath() %>/LogoutServlet">🚪 Logout</a>
    </div>
  </header>

  <div class="profile-container">
    <form class="profile-card" action="<%= request.getContextPath() %>/UpdateDoctorProfileServlet" method="post">
      <h2>Update Profile</h2>

      <% if (request.getParameter("success") != null) { %>
        <p style="color:#4CAF50;text-align:center;">✅ Profile updated successfully!</p>
      <% } else if (request.getAttribute("error") != null) { %>
        <p style="color:#f44336;text-align:center;"><%= request.getAttribute("error") %></p>
      <% } %>

      <label for="name">Full Name</label>
      <input type="text" id="name" name="name" value="<%= name %>" required>

      <label for="specialization">Specialization</label>
      <input type="text" id="specialization" name="specialization" value="<%= specialization %>">

      <label for="phone">Phone</label>
      <input type="text" id="phone" name="phone" value="<%= phone %>">

      <label for="bio">Bio</label>
      <textarea id="bio" name="bio"><%= bio %></textarea>

      <button type="submit">Save Changes</button>
    </form>
  </div>

  <footer>
    &copy; 2025 Healthcare Portal | All Rights Reserved.
  </footer>
</body>
</html>
