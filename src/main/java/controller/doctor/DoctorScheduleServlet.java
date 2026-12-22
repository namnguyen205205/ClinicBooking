package controller.doctor;

import dal.AppointmentDAO;
import dal.DoctorDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.Appointment;
import model.Doctor;
import model.User;

import java.io.IOException;
import java.util.List;

@WebServlet("/doctor/schedule")
public class DoctorScheduleServlet extends HttpServlet {
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("currentUser");
        Doctor doctor = doctorDAO.getByUserId(user.getId());
        if (doctor == null) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND, "Không tìm thấy hồ sơ bác sĩ.");
            return;
        }

        String dateStr = req.getParameter("date");
        String showAll = req.getParameter("all");
        java.sql.Date filterDate = null;
        if (!"1".equals(showAll)) {
            try {
                filterDate = (dateStr != null && !dateStr.isBlank())
                        ? java.sql.Date.valueOf(dateStr)
                        : java.sql.Date.valueOf(util.Validation.today());
            } catch (Exception e) {
                filterDate = java.sql.Date.valueOf(util.Validation.today());
            }
        }

        List<Appointment> appointments = appointmentDAO.getByDoctorAndDate(doctor.getId(), filterDate);
        long waitingExamCount = appointments.stream().filter(a -> "CHECKED_IN".equals(a.getStatus())).count();
        long notArrivedCount = appointments.stream().filter(a -> "CONFIRMED".equals(a.getStatus()) || "PENDING".equals(a.getStatus())).count();
        long completedCount = appointments.stream().filter(a -> "COMPLETED".equals(a.getStatus())).count();

        req.setAttribute("doctor", doctor);
        req.setAttribute("selectedDate", filterDate != null ? filterDate.toString() : "");
        req.setAttribute("todayStr", util.Validation.today().toString());
        req.setAttribute("showAll", "1".equals(showAll));
        req.setAttribute("appointments", appointments);
        req.setAttribute("waitingExamCount", waitingExamCount);
        req.setAttribute("notArrivedCount", notArrivedCount);
        req.setAttribute("completedCount", completedCount);
        req.getRequestDispatcher("/views/doctor/schedule.jsp").forward(req, resp);
    }
}
