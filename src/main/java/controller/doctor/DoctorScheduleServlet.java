package controller.doctor;

import dal.AppointmentDAO;
import dal.DoctorDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.Doctor;
import model.User;

import java.io.IOException;
import java.time.LocalDate;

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
            filterDate = (dateStr != null && !dateStr.isBlank())
                    ? java.sql.Date.valueOf(dateStr)
                    : java.sql.Date.valueOf(LocalDate.now());
        }

        req.setAttribute("doctor", doctor);
        req.setAttribute("selectedDate", filterDate != null ? filterDate.toString() : "");
        req.setAttribute("showAll", "1".equals(showAll));
        req.setAttribute("appointments", appointmentDAO.getByDoctorAndDate(doctor.getId(), filterDate));
        req.getRequestDispatcher("/views/doctor/schedule.jsp").forward(req, resp);
    }
}
