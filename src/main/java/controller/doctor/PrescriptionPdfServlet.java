package controller.doctor;

import dal.AppointmentDAO;
import dal.DoctorDAO;
import dal.MedicalRecordDAO;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.*;
import util.PdfPrescriptionUtil;

import java.io.IOException;

@WebServlet("/prescription-pdf")
public class PrescriptionPdfServlet extends HttpServlet {
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final MedicalRecordDAO recordDAO = new MedicalRecordDAO();
    private final DoctorDAO doctorDAO = new DoctorDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        try {
            int apptId = Integer.parseInt(req.getParameter("appointmentId"));
            Appointment appt = appointmentDAO.getById(apptId);
            MedicalRecord record = recordDAO.getByAppointmentId(apptId);
            if (appt == null || record == null) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Chưa có đơn thuốc cho lịch hẹn này.");
                return;
            }

            // Kiem tra quyen so huu chong IDOR
            boolean allowed = "ADMIN".equals(user.getRole())
                    || ("PATIENT".equals(user.getRole()) && appt.getPatientId() == user.getId());
            if (!allowed && "DOCTOR".equals(user.getRole())) {
                Doctor doc = doctorDAO.getByUserId(user.getId());
                allowed = (doc != null && doc.getId() == appt.getDoctorId());
            }
            if (!allowed) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Bạn không có quyền tải đơn thuốc này.");
                return;
            }

            resp.setContentType("application/pdf");
            resp.setHeader("Content-Disposition",
                    "inline; filename=\"DonThuoc_" + appt.getBookingCode() + ".pdf\"");
            PdfPrescriptionUtil.writePrescriptionPdf(resp.getOutputStream(), appt, record);
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Lỗi xuất PDF đơn thuốc.");
        }
    }
}
