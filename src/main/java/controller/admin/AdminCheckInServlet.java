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
        String q = req.getParameter("q");
        req.setAttribute("q", q);
        req.setAttribute("todayStr", util.Validation.today().toString());
        req.setAttribute("waitingArrivalList", appointmentDAO.getTodayForReception("CONFIRMED", q));
        req.setAttribute("todayList", appointmentDAO.getTodayForReception("CHECKED_IN", null));
        req.getRequestDispatcher("/views/admin/checkin.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String code = req.getParameter("bookingCode");
        if (code == null || code.isBlank()) {
            req.setAttribute("error", "Vui lòng nhập hoặc chọn mã phiếu hẹn cần tiếp nhận.");
        } else {
            String cleanCode = code.trim().toUpperCase();
            Appointment existing = appointmentDAO.getByBookingCode(cleanCode);
            if (existing == null) {
                req.setAttribute("error", "Không tìm thấy phiếu hẹn với mã: " + cleanCode);
            } else if (!existing.getAppointmentDate().toLocalDate().equals(util.Validation.today())) {
                req.setAttribute("error", "Phiếu hẹn " + cleanCode + " có ngày khám là "
                        + existing.getAppointmentDate() + " (chỉ tiếp nhận cấp số cho lịch hẹn đúng ngày hôm nay).");
            } else if ("CANCELLED".equals(existing.getStatus()) || "COMPLETED".equals(existing.getStatus())) {
                req.setAttribute("error", "Phiếu hẹn " + cleanCode + " đang ở trạng thái: " + existing.getStatusLabel() + ".");
            } else {
                Appointment checked = appointmentDAO.checkInByCode(cleanCode);
                if (checked != null) {
                    req.setAttribute("checkedAppt", checked);
                    req.setAttribute("success", "Đã tiếp nhận bệnh nhân " + checked.getPatientName()
                            + " — Số thứ tự #" + checked.getQueueNumber() + " tại phòng " + checked.getRoomNumber());
                } else {
                    req.setAttribute("error", "Không thể tiếp nhận mã phiếu: " + cleanCode);
                }
            }
        }
        doGet(req, resp);
    }
}
