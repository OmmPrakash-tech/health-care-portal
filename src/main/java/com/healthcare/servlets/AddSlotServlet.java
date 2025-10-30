package com.healthcare.servlets;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.*;
import java.sql.*;
import com.healthcare.config.DBUtil;

@WebServlet("/doctor/AddSlotServlet")
public class AddSlotServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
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

        String slotDate = request.getParameter("slot_date");
        String startTime = request.getParameter("start_time");
        String endTime = request.getParameter("end_time");
        String maxCapacityStr = request.getParameter("max_capacity");

        if (slotDate == null || startTime == null || endTime == null || maxCapacityStr == null) {
            response.sendRedirect(request.getContextPath() + "/doctor/manage-slots.jsp?error=Missing+fields");
            return;
        }

        int maxCapacity;
        try {
            maxCapacity = Integer.parseInt(maxCapacityStr);
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/doctor/manage-slots.jsp?error=Invalid+capacity");
            return;
        }

        try (Connection conn = DBUtil.getConnection()) {
            String sql = "INSERT INTO slots (doctor_id, slot_date, start_time, end_time, max_capacity) VALUES (?, ?, ?, ?, ?)";
            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setInt(1, doctorId);
            ps.setString(2, slotDate);
            ps.setString(3, startTime);
            ps.setString(4, endTime);
            ps.setInt(5, maxCapacity);
            ps.executeUpdate();

            response.sendRedirect(request.getContextPath() + "/doctor/manage-slots.jsp?success=Slot+Added+Successfully");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/doctor/manage-slots.jsp?error=Database+Error");
        }
    }
}
