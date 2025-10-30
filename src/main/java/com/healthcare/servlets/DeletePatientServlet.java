package com.healthcare.servlets;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import com.healthcare.config.DBUtil;

@WebServlet("/admin/DeletePatientServlet")
public class DeletePatientServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || !"admin".equals(session.getAttribute("role"))) {
            res.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String idStr = req.getParameter("id");
        if (idStr == null || idStr.trim().isEmpty()) {
            res.sendRedirect(req.getContextPath() + "/admin/manage-patients.jsp?error=Invalid+Patient+ID");
            return;
        }

        try (Connection con = DBUtil.getConnection()) {
            int patientId = Integer.parseInt(idStr);

            // Start transaction
            con.setAutoCommit(false);

            try {
                // 1️⃣ Delete bookings
                String deleteBookingsSql = "DELETE FROM bookings WHERE user_id = ?";
                try (PreparedStatement psBookings = con.prepareStatement(deleteBookingsSql)) {
                    psBookings.setInt(1, patientId);
                    psBookings.executeUpdate();
                }

                // 2️⃣ Delete other related tables if any
                // Example: appointments, medical_records, etc.
                // String deleteAppointmentsSql = "DELETE FROM appointments WHERE user_id = ?";
                // ...

                // 3️⃣ Delete user
                String deletePatientSql = "DELETE FROM users WHERE id = ?";
                int deleted;
                try (PreparedStatement psPatient = con.prepareStatement(deletePatientSql)) {
                    psPatient.setInt(1, patientId);
                    deleted = psPatient.executeUpdate();
                }

                if (deleted > 0) {
                    con.commit();
                    res.sendRedirect(req.getContextPath() + "/admin/manage-patients.jsp?success=Patient+deleted");
                } else {
                    con.rollback();
                    res.sendRedirect(req.getContextPath() + "/admin/manage-patients.jsp?error=Patient+not+found");
                }

            } catch (SQLException e) {
                con.rollback();
                e.printStackTrace();
                res.sendRedirect(req.getContextPath() + "/admin/manage-patients.jsp?error=Database+Error");
            } finally {
                con.setAutoCommit(true);
            }

        } catch (NumberFormatException e) {
            res.sendRedirect(req.getContextPath() + "/admin/manage-patients.jsp?error=Invalid+ID+Format");
        } catch (SQLException e) {
            e.printStackTrace();
            res.sendRedirect(req.getContextPath() + "/admin/manage-patients.jsp?error=Database+Error");
        }
    }
}
