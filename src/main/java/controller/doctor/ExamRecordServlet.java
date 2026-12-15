package controller.doctor;

import dal.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.*;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/doctor/exam")
public class ExamRecordServlet extends HttpServlet {
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final MedicineDAO medicineDAO = new MedicineDAO();
    private final MedicalRecordDAO recordDAO = new MedicalRecordDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("currentUser");
        Doctor doctor = doctorDAO.getByUserId(user.getId());
        try {
            int apptId = Integer.parseInt(req.getParameter("appointmentId"));
            Appointment appt = appointmentDAO.getById(apptId);
            if (appt == null || doctor == null || appt.getDoctorId() != doctor.getId()) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Không có quyền khám lịch hẹn này.");
                return;
            }
            req.setAttribute("appointment", appt);
            req.setAttribute("medicines", medicineDAO.getAllActive());
            req.setAttribute("existingRecord", recordDAO.getByAppointmentId(apptId));
            req.getRequestDispatcher("/views/doctor/exam-form.jsp").forward(req, resp);
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/doctor/schedule");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        User user = (User) req.getSession().getAttribute("currentUser");
        Doctor doctor = doctorDAO.getByUserId(user.getId());

        try {
            int apptId = Integer.parseInt(req.getParameter("appointmentId"));
            Appointment appt = appointmentDAO.getById(apptId);
            if (appt == null || doctor == null || appt.getDoctorId() != doctor.getId()) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }

            String diagnosis = req.getParameter("diagnosis");
            String doctorNotes = req.getParameter("doctorNotes");
            String reExamStr = req.getParameter("reExamDate");
            java.sql.Date reExamDate = (reExamStr != null && !reExamStr.isBlank())
                    ? java.sql.Date.valueOf(reExamStr) : null;

            String[] medIds = req.getParameterValues("medicineId");
            String[] quantities = req.getParameterValues("quantity");
            String[] dosages = req.getParameterValues("dosage");

            List<PrescriptionItem> items = new ArrayList<>();
            if (medIds != null) {
                for (int i = 0; i < medIds.length; i++) {
                    if (medIds[i] == null || medIds[i].isBlank()) continue;
                    int mId = Integer.parseInt(medIds[i]);
                    int qty = (quantities != null && i < quantities.length && !quantities[i].isBlank())
                            ? Integer.parseInt(quantities[i]) : 1;
                    String dosage = (dosages != null && i < dosages.length) ? dosages[i] : "Theo hướng dẫn bác sĩ";
                    PrescriptionItem item = new PrescriptionItem();
                    item.setMedicineId(mId);
                    item.setQuantity(qty);
                    item.setDosage(dosage);
                    items.add(item);
                }
            }

            boolean ok = recordDAO.completeExamAndCreateInvoice(apptId, diagnosis, doctorNotes, reExamDate, items);
            if (ok) {
                resp.sendRedirect(req.getContextPath() + "/doctor/schedule?all=1&saved=1");
            } else {
                req.setAttribute("error", "Lưu bệnh án thất bại (kiểm tra tồn kho thuốc hoặc lịch hẹn đã có bệnh án).");
                doGet(req, resp);
            }
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendRedirect(req.getContextPath() + "/doctor/schedule");
        }
    }
}
