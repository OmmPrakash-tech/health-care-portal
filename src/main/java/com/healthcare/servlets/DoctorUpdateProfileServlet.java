package com.healthcare.servlets;

import com.healthcare.config.DBUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

@WebServlet("/UpdateDoctorProfileServlet")
public class DoctorUpdateProfileServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || !"doctor".equals(session.getAttribute("role"))) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        int doctorId = (int) session.getAttribute("userId");
        String name = req.getParameter("name");
        String specialization = req.getParameter("specialization");
        String phone = req.getParameter("phone");
        String bio = req.getParameter("bio");

        // Validate inputs
        if (name == null || name.trim().length() < 2) {
            req.setAttribute("error", "Name must be at least 2 characters long.");
            req.getRequestDispatcher("/doctor/doctor-profile.jsp").forward(req, resp);
            return;
        }

        try (Connection conn = DBUtil.getConnection()) {

            String sql = "UPDATE doctors "
                       + "SET name = ?, specialization = ?, phone = ?, bio = ? "
                       + "WHERE id = ?";

            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, name.trim());
            ps.setString(2, (specialization != null && !specialization.trim().isEmpty()) ? specialization.trim() : null);
            ps.setString(3, (phone != null && !phone.trim().isEmpty()) ? phone.trim() : null);
            ps.setString(4, (bio != null && !bio.trim().isEmpty()) ? bio.trim() : null);
            ps.setInt(5, doctorId);

            int rows = ps.executeUpdate();

            if (rows > 0) {
                // Update session info
                session.setAttribute("userName", name.trim());
                resp.sendRedirect(req.getContextPath() + "/doctor/doctor-profile.jsp?success=1");
            } else {
                req.setAttribute("error", "No changes were made.");
                req.getRequestDispatcher("/doctor/doctor-profile.jsp").forward(req, resp);
            }

        } catch (SQLException e) {
            e.printStackTrace();
            req.setAttribute("error", "Database error: " + e.getMessage());
            req.getRequestDispatcher("/doctor/doctor-profile.jsp").forward(req, resp);
        }
    }
}
