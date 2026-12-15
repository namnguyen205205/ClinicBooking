package controller.admin;

import dal.AppointmentDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.Appointment;

import java.io.IOException;

@WebServlet("/admin/checkin")
public class AdminCheckInServlet extends HttpServlet {
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("todayList", appointmentDAO.getAll("CHECKED_IN"));
        req.getRequestDispatcher("/views/admin/checkin.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String code = req.getParameter("bookingCode");
        if (code == null || code.isBlank()) {
            req.setAttribute("error", "Vui lòng nhập hoặc quét mã lịch hẹn.");
        } else {
            Appointment checked = appointmentDAO.checkInByCode(code);
            if (checked != null) {
                req.setAttribute("checkedAppt", checked);
                req.setAttribute("success", "Check-in thành công! Số thứ tự phòng "
                        + checked.getRoomNumber() + " là #" + checked.getQueueNumber());
            } else {
                req.setAttribute("error", "Không tìm thấy mã lịch hẹn hợp lệ (hoặc lịch đã hủy/hoàn thành): " + code);
            }
        }
        req.setAttribute("todayList", appointmentDAO.getAll("CHECKED_IN"));
        req.getRequestDispatcher("/views/admin/checkin.jsp").forward(req, resp);
    }
}
