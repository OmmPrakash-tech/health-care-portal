package com.healthcare.servlets;

import java.io.*;
import java.sql.*;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import com.healthcare.config.DBUtil;

@WebServlet("/DownloadPrescriptionServlet")
public class DownloadPrescriptionServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String prescIdStr = request.getParameter("id");
        if (prescIdStr == null) {
            response.getWriter().println("Prescription ID is missing!");
            return;
        }

        int prescId = Integer.parseInt(prescIdStr);

        try (Connection con = DBUtil.getConnection()) {
            String sql = "SELECT pdf_path FROM prescriptions WHERE id = ?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setInt(1, prescId);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                String pdfPath = rs.getString("pdf_path");

                if (pdfPath == null || pdfPath.isEmpty()) {
                    response.getWriter().println("PDF not available.");
                    return;
                }

                File file = new File(pdfPath);
                if (!file.exists()) {
                    response.getWriter().println("PDF file not found.");
                    return;
                }

                response.setContentType("application/pdf");
                response.setHeader("Content-Disposition", "attachment; filename=\"" + file.getName() + "\"");

                try (FileInputStream fis = new FileInputStream(file);
                     OutputStream os = response.getOutputStream()) {

                    byte[] buffer = new byte[4096];
                    int bytesRead;
                    while ((bytesRead = fis.read(buffer)) != -1) {
                        os.write(buffer, 0, bytesRead);
                    }
                }

            } else {
                response.getWriter().println("Prescription not found!");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Error downloading PDF.");
        }
    }
}
