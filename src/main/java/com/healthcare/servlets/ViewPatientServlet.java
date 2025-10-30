package com.healthcare.servlets;

import java.io.IOException;
import java.sql.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import com.healthcare.config.DBUtil;

@WebServlet("/admin/ViewPatientServlet") // ✅ Must match JSP link
public class ViewPatientServlet extends HttpServlet {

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
            String sql = "SELECT * FROM users WHERE id = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, Integer.parseInt(idStr));
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                req.setAttribute("id", rs.getInt("id"));
                req.setAttribute("name", rs.getString("name"));
                req.setAttribute("email", rs.getString("email"));
                req.setAttribute("phone", rs.getString("phone"));
                req.setAttribute("dob", rs.getDate("dob"));
                req.setAttribute("gender", rs.getString("gender"));

                req.getRequestDispatcher("/admin/view-patient.jsp").forward(req, res);
            } else {
                res.sendRedirect(req.getContextPath() + "/admin/manage-patients.jsp?error=Patient+not+found");
            }

        } catch (SQLException e) {
            e.printStackTrace();
            res.sendRedirect(req.getContextPath() + "/admin/manage-patients.jsp?error=Database+Error");
        }
    }
}
