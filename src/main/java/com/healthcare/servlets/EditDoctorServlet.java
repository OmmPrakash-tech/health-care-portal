package com.healthcare.servlets;

import java.io.IOException;
import java.sql.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import com.healthcare.config.DBUtil;

@WebServlet("/EditDoctorServlet")
public class EditDoctorServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        // ✅ Check if admin is logged in
        if (session == null || !"admin".equals(session.getAttribute("role"))) {
            res.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String idStr = req.getParameter("id");
        if (idStr == null || idStr.trim().isEmpty()) {
            res.sendRedirect(req.getContextPath() + "/admin/manage-doctors.jsp?error=Invalid+Doctor+ID");
            return;
        }

        try (Connection con = DBUtil.getConnection()) {
            int doctorId = Integer.parseInt(idStr);

            // ✅ Fetch doctor details
            String sql = "SELECT * FROM doctors WHERE id = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, doctorId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                // ✅ Store doctor info in request attributes (not ResultSet directly)
                req.setAttribute("id", rs.getInt("id"));
                req.setAttribute("name", rs.getString("name"));
                req.setAttribute("email", rs.getString("email"));
                req.setAttribute("specialization", rs.getString("specialization"));
                req.setAttribute("isActive", rs.getBoolean("is_active"));

                // ✅ Forward to JSP page for editing
                req.getRequestDispatcher("/admin/edit-doctor.jsp").forward(req, res);
            } else {
                res.sendRedirect(req.getContextPath() + "/admin/manage-doctors.jsp?error=Doctor+not+found");
            }

        } catch (NumberFormatException e) {
            res.sendRedirect(req.getContextPath() + "/admin/manage-doctors.jsp?error=Invalid+ID+Format");
        } catch (SQLException e) {
            e.printStackTrace();
            res.sendRedirect(req.getContextPath() + "/admin/manage-doctors.jsp?error=Database+Error");
        }
    }
}
