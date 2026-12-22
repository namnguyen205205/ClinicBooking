package controller.patient;

import dal.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.Doctor;
import model.User;
import util.EmailUtil;
import util.VietQRUtil;

import java.io.IOException;
import java.time.LocalDate;

@WebServlet("/patient/booking")
public class BookingServlet extends HttpServlet {
    private final PatientProfileDAO profileDAO = new PatientProfileDAO();
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final ServiceDAO serviceDAO = new ServiceDAO();
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("currentUser");
        req.setAttribute("profiles", profileDAO.getByUserId(user.getId()));
        req.setAttribute("doctors", doctorDAO.getAll());
        req.setAttribute("services", serviceDAO.getAllActive());
        req.setAttribute("selectedDoctorId", req.getParameter("doctorId"));
        req.setAttribute("today", util.Validation.today().toString());
        req.setAttribute("maxDate", util.Validation.today().plusDays(90).toString());
        req.getRequestDispatcher("/views/patient/booking.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        User user = (User) req.getSession().getAttribute("currentUser");
        try {
            int profileId = Integer.parseInt(req.getParameter("profileId"));
            int doctorId = Integer.parseInt(req.getParameter("doctorId"));
            int slotId = Integer.parseInt(req.getParameter("slotId"));
            String serviceIdStr = req.getParameter("serviceId");
            Integer serviceId = (serviceIdStr != null && !serviceIdStr.isBlank()) ? Integer.parseInt(serviceIdStr) : null;
            java.sql.Date apptDate = java.sql.Date.valueOf(util.Validation.bookingDate(req.getParameter("appointmentDate")));
            String symptoms = util.Validation.text(req.getParameter("symptoms"), "Triệu chứng", 4000);

            if (profileDAO.getByIdAndUser(profileId, user.getId()) == null) {
                req.setAttribute("error", "Hồ sơ người khám không hợp lệ.");
                doGet(req, resp);
                return;
            }

            String bookingCode = appointmentDAO.createBooking(
                    user.getId(), profileId, doctorId, serviceId, apptDate, slotId, symptoms);
            if (bookingCode == null) {
                req.setAttribute("error", "Không thể đặt lịch: giờ đã qua/đã kín, bác sĩ không làm việc hoặc dịch vụ không thuộc chuyên khoa. Hãy tải lại khung giờ.");
                doGet(req, resp);
                return;
            }

            Doctor doc = doctorDAO.getById(doctorId);
            String qrUrl = VietQRUtil.buildCheckInQrUrl(bookingCode);
            String html = String.format("""
                <h3>Xác nhận đặt lịch khám thành công - ClinicCare</h3>
                <p>Mã đặt lịch: <b>%s</b></p>
                <p>Bác sĩ: <b>%s</b> (%s)</p>
                <p>Ngày khám: <b>%s</b></p>
                <p>Vui lòng đưa mã QR sau tại quầy lễ tân để Check-in nhanh:</p>
                <img src="%s" alt="QR Check-in"/>
                """,
                bookingCode,
                doc != null ? EmailUtil.escapeHtml(doc.getFullName()) : "",
                doc != null ? EmailUtil.escapeHtml(doc.getRoomNumber()) : "",
                apptDate,
                qrUrl
            );
            EmailUtil.sendHtmlEmailAsync(user.getEmail(), "[ClinicCare] Xác nhận lịch hẹn " + bookingCode, html);

            resp.sendRedirect(req.getContextPath() + "/patient/appointments?booked=" + bookingCode);
        } catch (NumberFormatException e) {
            req.setAttribute("error", "Vui lòng chọn bác sĩ, ngày khám và khung giờ trước khi gửi đăng ký.");
            doGet(req, resp);
        } catch (IllegalArgumentException e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
        } catch (Exception e) {
            req.setAttribute("error", "Chưa thể ghi nhận phiếu đặt khám. Vui lòng kiểm tra thông tin và thử lại.");
            doGet(req, resp);
        }
    }
}
