package controller.patient;

import dal.AppointmentDAO;
import dal.InvoiceDAO;
import dal.MedicalRecordDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.Appointment;
import model.MedicalRecord;
import model.User;

import java.io.IOException;

@WebServlet("/patient/record")
public class RecordDetailServlet extends HttpServlet {
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();
    private final MedicalRecordDAO recordDAO = new MedicalRecordDAO();
    private final InvoiceDAO invoiceDAO = new InvoiceDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("currentUser");
        try {
            int apptId = Integer.parseInt(req.getParameter("appointmentId"));
            Appointment appt = appointmentDAO.getById(apptId);
            if (appt == null || appt.getPatientId() != user.getId()) {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN, "Bạn không có quyền xem bệnh án này.");
                return;
            }
            MedicalRecord record = recordDAO.getByAppointmentId(apptId);
            req.setAttribute("appointment", appt);
            req.setAttribute("record", record);
            req.setAttribute("invoice", invoiceDAO.getByAppointmentId(apptId));
            req.getRequestDispatcher("/views/patient/record-detail.jsp").forward(req, resp);
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/patient/appointments");
        }
    }
}
