package com.healthcare.servlets;

import java.io.File;
import java.io.IOException;
import java.sql.*;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import com.healthcare.config.DBUtil;
import com.itextpdf.kernel.pdf.PdfWriter;
import com.itextpdf.kernel.pdf.PdfDocument;
import com.itextpdf.layout.Document;
import com.itextpdf.layout.element.Paragraph;

@WebServlet("/doctor/CompleteVisitServlet")
public class CompleteVisitServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || !"doctor".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        int doctorId = (int) session.getAttribute("userId");
        int bookingId = Integer.parseInt(request.getParameter("booking_id"));
        String symptoms = request.getParameter("symptoms");
        String diagnosis = request.getParameter("diagnosis");
        String medicines = request.getParameter("medicines");
        String instructions = request.getParameter("instructions");

        Connection con = null;

        try {
            con = DBUtil.getConnection();
            con.setAutoCommit(false); // start transaction

            // 1️⃣ Insert into visits
            String sqlVisit = "INSERT INTO visits (booking_id, symptoms, diagnosis, doctor_notes) VALUES (?,?,?,?)";
            PreparedStatement psVisit = con.prepareStatement(sqlVisit, Statement.RETURN_GENERATED_KEYS);
            psVisit.setInt(1, bookingId);
            psVisit.setString(2, symptoms);
            psVisit.setString(3, diagnosis);
            psVisit.setString(4, ""); // optional notes
            psVisit.executeUpdate();

            ResultSet rsVisitKey = psVisit.getGeneratedKeys();
            int visitId = 0;
            if (rsVisitKey.next()) {
                visitId = rsVisitKey.getInt(1);
            }

            // 2️⃣ Get patient ID
            String sqlUser = "SELECT user_id FROM bookings WHERE id=?";
            PreparedStatement psUser = con.prepareStatement(sqlUser);
            psUser.setInt(1, bookingId);
            ResultSet rsUser = psUser.executeQuery();
            int userId = 0;
            if (rsUser.next()) {
                userId = rsUser.getInt("user_id");
            }

            // 3️⃣ Generate PDF
            String uploadDir = getServletContext().getRealPath("/") + "uploads/prescriptions/";
            new File(uploadDir).mkdirs();
            String pdfFileName = "Prescription_" + visitId + ".pdf";
            String pdfPath = uploadDir + pdfFileName;

            PdfWriter writer = new PdfWriter(pdfPath);
            PdfDocument pdf = new PdfDocument(writer);
            Document document = new Document(pdf);

            document.add(new Paragraph("Healthcare Portal Prescription"));
            document.add(new Paragraph("Doctor ID: " + doctorId));
            document.add(new Paragraph("Patient ID: " + userId));
            document.add(new Paragraph("Symptoms: " + symptoms));
            document.add(new Paragraph("Diagnosis: " + diagnosis));
            document.add(new Paragraph("Prescription: " + medicines));
            document.add(new Paragraph("Instructions: " + instructions));

            document.close();

            // 4️⃣ Insert into prescriptions
            String sqlPresc = "INSERT INTO prescriptions (visit_id, doctor_id, user_id, medicines, instructions, pdf_path) VALUES (?,?,?,?,?,?)";
            PreparedStatement psPresc = con.prepareStatement(sqlPresc);
            psPresc.setInt(1, visitId);
            psPresc.setInt(2, doctorId);
            psPresc.setInt(3, userId);
            psPresc.setString(4, medicines);
            psPresc.setString(5, instructions);
            psPresc.setString(6, "uploads/prescriptions/" + pdfFileName);
            psPresc.executeUpdate();

            // 5️⃣ Update booking status to COMPLETED
            String sqlBooking = "UPDATE bookings SET status='COMPLETED' WHERE id=?";
            PreparedStatement psBooking = con.prepareStatement(sqlBooking);
            psBooking.setInt(1, bookingId);
            psBooking.executeUpdate();

            con.commit(); // commit all changes
            response.sendRedirect(request.getContextPath() + "/doctor/view-appointments.jsp?success=Visit+completed");

        } catch (Exception e) {
            e.printStackTrace();
            if (con != null) {
                try { con.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
            response.sendRedirect(request.getContextPath() + "/doctor/view-appointments.jsp?error=Cannot+complete+visit");
        } finally {
            if (con != null) try { con.setAutoCommit(true); con.close(); } catch (SQLException ex) { ex.printStackTrace(); }
        }
    }
}
