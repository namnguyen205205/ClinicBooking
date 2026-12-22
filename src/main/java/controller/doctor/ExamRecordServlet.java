package controller.doctor;

import dal.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.*;

import java.io.IOException;
import java.util.*;

@WebServlet("/doctor/exam")
public class ExamRecordServlet extends HttpServlet {
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final MedicineDAO medicineDAO = new MedicineDAO();
    private final MedicalRecordDAO recordDAO = new MedicalRecordDAO();
    private final InvoiceDAO invoiceDAO = new InvoiceDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("currentUser");
        Doctor doctor = doctorDAO.getByUserId(user.getId());
        try {
            int apptId = Integer.parseInt(req.getParameter("appointmentId"));
            Appointment appt = appointmentDAO.getById(apptId);
            if (appt == null || doctor == null || appt.getDoctorId() != doctor.getId()) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Không có quyền truy cập hồ sơ khám này.");
                return;
            }
            if ("COMPLETED".equals(appt.getStatus())) {
                req.setAttribute("appointment", appt);
                req.setAttribute("existingRecord", recordDAO.getByAppointmentId(apptId));
                req.setAttribute("invoice", invoiceDAO.getByAppointmentId(apptId));
                req.setAttribute("readOnlyMode", true);
                req.getRequestDispatcher("/views/doctor/exam-form.jsp").forward(req, resp);
                return;
            }
            if (!"CHECKED_IN".equals(appt.getStatus())) {
                resp.sendRedirect(req.getContextPath() + "/doctor/schedule?notCheckedIn=1");
                return;
            }
            req.setAttribute("appointment", appt);
            req.setAttribute("medicines", medicineDAO.getAllActive());
            req.setAttribute("minReExamDate", util.Validation.today().plusDays(1).toString());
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

        String rawDiag = req.getParameter("diagnosis");
        String rawNotes = req.getParameter("doctorNotes");
        String reExamStr = req.getParameter("reExamDate");
        req.setAttribute("draftDiagnosis", rawDiag);
        req.setAttribute("draftNotes", rawNotes);
        req.setAttribute("draftReExamDate", reExamStr);

        try {
            int apptId = Integer.parseInt(req.getParameter("appointmentId"));
            Appointment appt = appointmentDAO.getById(apptId);
            if (appt == null || doctor == null || appt.getDoctorId() != doctor.getId()) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN);
                return;
            }

            String diagnosis = util.Validation.text(rawDiag, "Chẩn đoán", 4000);
            String doctorNotes = util.Validation.optional(rawNotes, "Lời dặn", 4000);
            java.sql.Date reExamDate = null;
            if (reExamStr != null && !reExamStr.isBlank()) {
                reExamDate = java.sql.Date.valueOf(reExamStr);
                if (!reExamDate.toLocalDate().isAfter(util.Validation.today())) {
                    throw new IllegalArgumentException("Ngày hẹn tái khám phải sau ngày hôm nay.");
                }
            }

            String[] medIds = req.getParameterValues("medicineId");
            String[] quantities = req.getParameterValues("quantity");
            String[] dosages = req.getParameterValues("dosage");

            Map<Integer, PrescriptionItem> merged = new LinkedHashMap<>();
            if (medIds != null) {
                for (int i = 0; i < medIds.length; i++) {
                    if (medIds[i] == null || medIds[i].isBlank()) continue;
                    int mId = util.Validation.positive(medIds[i]);
                    int qty = (quantities != null && i < quantities.length && !quantities[i].isBlank())
                            ? util.Validation.positive(quantities[i]) : 1;
                    String dosageRaw = (dosages != null && i < dosages.length) ? dosages[i] : "";
                    String dosage = (dosageRaw == null || dosageRaw.isBlank())
                            ? "Dùng theo hướng dẫn của bác sĩ"
                            : util.Validation.text(dosageRaw, "Cách dùng", 255);

                    PrescriptionItem existing = merged.get(mId);
                    if (existing != null) {
                        existing.setQuantity(existing.getQuantity() + qty);
                    } else {
                        PrescriptionItem item = new PrescriptionItem();
                        item.setMedicineId(mId);
                        item.setQuantity(qty);
                        item.setDosage(dosage);
                        merged.put(mId, item);
                    }
                }
            }

            boolean ok = recordDAO.completeExamAndCreateInvoice(
                    apptId, diagnosis, doctorNotes, reExamDate, new ArrayList<>(merged.values()));
            if (ok) {
                resp.sendRedirect(req.getContextPath() + "/doctor/schedule?date=" + appt.getAppointmentDate() + "&saved=1");
            } else {
                req.setAttribute("error", "Không thể lưu phiếu khám: số lượng thuốc vượt quá tồn kho hoặc ca khám đã được xử lý.");
                doGet(req, resp);
            }
        } catch (IllegalArgumentException e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "Dữ liệu phiếu khám chưa hợp lệ. Vui lòng kiểm tra lại chẩn đoán, số lượng thuốc và ngày tái khám.");
            doGet(req, resp);
        }
    }
}
