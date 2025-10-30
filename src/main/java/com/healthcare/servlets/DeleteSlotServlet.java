package com.healthcare.servlets;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.*;
import java.sql.*;
import com.healthcare.config.DBUtil;

@WebServlet("/doctor/DeleteSlotServlet")
public class DeleteSlotServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"doctor".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        Integer doctorIdObj = (Integer) session.getAttribute("doctorId");
        if (doctorIdObj == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        int doctorId = doctorIdObj.intValue();

        String slotIdStr = request.getParameter("id");
        if (slotIdStr == null) {
            response.sendRedirect(request.getContextPath() + "/doctor/manage-slots.jsp?error=Invalid+Slot+ID");
            return;
        }

        int slotId;
        try {
            slotId = Integer.parseInt(slotIdStr);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/doctor/manage-slots.jsp?error=Invalid+Slot+ID");
            return;
        }

        try (Connection conn = DBUtil.getConnection()) {
            String sql = "DELETE FROM slots WHERE id = ? AND doctor_id = ?";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, slotId);
            ps.setInt(2, doctorId);
            int rows = ps.executeUpdate();

            if (rows > 0) {
                response.sendRedirect(request.getContextPath() + "/doctor/manage-slots.jsp?success=Slot+Deleted");
            } else {
                response.sendRedirect(request.getContextPath() + "/doctor/manage-slots.jsp?error=Slot+Not+Found");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/doctor/manage-slots.jsp?error=Database+Error");
        }
    }
}
