package com.healthcare.servlets;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import com.healthcare.config.DBUtil;
import org.mindrot.jbcrypt.BCrypt;

@WebServlet("/UpdateAdminProfileServlet")
public class UpdateAdminProfileServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || !"admin".equals(session.getAttribute("role"))) {
            res.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        int adminId = (Integer) session.getAttribute("userId");
        String name = req.getParameter("name");
        String email = req.getParameter("email");
        String password = req.getParameter("password");

        try (Connection con = DBUtil.getConnection()) {
            String sql;
            if (password != null && !password.isEmpty()) {
                String hashed = BCrypt.hashpw(password, BCrypt.gensalt());
                sql = "UPDATE admins SET name=?, email=?, password_hash=? WHERE id=?";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setString(1, name);
                    ps.setString(2, email);
                    ps.setString(3, hashed);
                    ps.setInt(4, adminId);
                    ps.executeUpdate();
                }
            } else {
                sql = "UPDATE admins SET name=?, email=? WHERE id=?";
                try (PreparedStatement ps = con.prepareStatement(sql)) {
                    ps.setString(1, name);
                    ps.setString(2, email);
                    ps.setInt(3, adminId);
                    ps.executeUpdate();
                }
            }

            // Update session values
            session.setAttribute("userName", name);
            session.setAttribute("userEmail", email);

            res.sendRedirect(req.getContextPath() + "/admin/profile-settings.jsp?success=Profile+updated");

        } catch (SQLException e) {
            e.printStackTrace();
            res.sendRedirect(req.getContextPath() + "/admin/profile-settings.jsp?error=Database+error");
        }
    }
}
