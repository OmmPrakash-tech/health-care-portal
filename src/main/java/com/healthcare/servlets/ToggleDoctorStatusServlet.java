package com.healthcare.servlets;

import java.io.IOException;
import java.sql.*;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import com.healthcare.config.DBUtil;

@WebServlet("/ToggleDoctorStatusServlet")
public class ToggleDoctorStatusServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);

        // ✅ Check admin session
        if (session == null || !"admin".equals(session.getAttribute("role"))) {
            res.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String idStr = req.getParameter("id");
        if (idStr == null || idStr.trim().isEmpty()) {
            res.sendRedirect(req.getContextPath() + "/admin/manage-doctors.jsp?error=Invalid+Doctor+ID");
            return;
        }

        try {
            int doctorId = Integer.parseInt(idStr);

            try (Connection con = DBUtil.getConnection()) {
                // ✅ Fetch current status
                String getQuery = "SELECT is_active FROM doctors WHERE id = ?";
                PreparedStatement ps = con.prepareStatement(getQuery);
                ps.setInt(1, doctorId);
                ResultSet rs = ps.executeQuery();

                if (rs.next()) {
                    boolean currentStatus = rs.getBoolean("is_active");
                    boolean newStatus = !currentStatus;

                    // ✅ Update status
                    String updateQuery = "UPDATE doctors SET is_active = ? WHERE id = ?";
                    PreparedStatement updatePs = con.prepareStatement(updateQuery);
                    updatePs.setBoolean(1, newStatus);
                    updatePs.setInt(2, doctorId);
                    updatePs.executeUpdate();
                }

                // ✅ Redirect back to the correct JSP file (make sure file name matches)
                res.sendRedirect(req.getContextPath() + "/admin/manage-doctors.jsp?success=Status+updated");
            } catch (SQLException e) {
                e.printStackTrace();
                res.sendRedirect(req.getContextPath() + "/admin/manage-doctors.jsp?error=Database+Error");
            }

        } catch (NumberFormatException e) {
            res.sendRedirect(req.getContextPath() + "/admin/manage-doctors.jsp?error=Invalid+ID+Format");
        }
    }
}
