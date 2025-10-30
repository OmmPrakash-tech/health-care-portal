package com.healthcare.servlets;

import java.io.IOException;
import java.sql.*;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import com.healthcare.config.DBUtil;

@WebServlet("/UpdateDoctorServlet")
public class UpdateDoctorServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        // ✅ Check if admin is logged in
        if (session == null || !"admin".equals(session.getAttribute("role"))) {
            res.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        // ✅ Get form parameters
        String idStr = req.getParameter("id");
        String name = req.getParameter("name");
        String email = req.getParameter("email");
        String specialization = req.getParameter("specialization");
        String isActiveStr = req.getParameter("isActive");

        if (idStr == null || name == null || email == null || specialization == null || isActiveStr == null) {
            res.sendRedirect(req.getContextPath() + "/admin/manage-doctors.jsp?error=Missing+fields");
            return;
        }

        try (Connection con = DBUtil.getConnection()) {

            int id = Integer.parseInt(idStr);
            boolean isActive = Boolean.parseBoolean(isActiveStr);

            String sql = "UPDATE doctors SET name=?, email=?, specialization=?, is_active=? WHERE id=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, name);
            ps.setString(2, email);
            ps.setString(3, specialization);
            ps.setBoolean(4, isActive);
            ps.setInt(5, id);

            int updated = ps.executeUpdate();

            if (updated > 0) {
                res.sendRedirect(req.getContextPath() + "/admin/manage-doctors.jsp?success=Doctor+updated+successfully");
            } else {
                res.sendRedirect(req.getContextPath() + "/admin/manage-doctors.jsp?error=Doctor+not+found");
            }

        } catch (NumberFormatException e) {
            res.sendRedirect(req.getContextPath() + "/admin/manage-doctors.jsp?error=Invalid+ID+format");
        } catch (SQLException e) {
            e.printStackTrace();
            res.sendRedirect(req.getContextPath() + "/admin/manage-doctors.jsp?error=Database+error");
        }
    }
}
