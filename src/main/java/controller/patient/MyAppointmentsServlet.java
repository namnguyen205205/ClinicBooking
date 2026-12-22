package controller.patient;

import dal.AppointmentDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.User;

import java.io.IOException;

@WebServlet("/patient/appointments")
public class MyAppointmentsServlet extends HttpServlet {
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("currentUser");
        req.setAttribute("appointments", appointmentDAO.getByPatientId(user.getId()));
        req.getRequestDispatcher("/views/patient/my-appointments.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        User user = (User) req.getSession().getAttribute("currentUser");
        String action = req.getParameter("action");
        boolean ok = false;
        if ("cancel".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            String reason = util.Validation.optional(req.getParameter("reason"), "Lý do hủy", 255);
            ok = appointmentDAO.cancelByPatient(id, user.getId(),
                    (reason == null || reason.isBlank()) ? "Bệnh nhân tự hủy lịch" : reason);
        }
        resp.sendRedirect(req.getContextPath() + "/patient/appointments?" + (ok ? "cancelled=1" : "failed=1"));
    }
}
