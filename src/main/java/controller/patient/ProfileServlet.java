package controller.patient;

import dal.PatientProfileDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.PatientProfile;
import model.User;

import java.io.IOException;

@WebServlet("/patient/profiles")
public class ProfileServlet extends HttpServlet {
    private final PatientProfileDAO profileDAO = new PatientProfileDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        User user = (User) req.getSession().getAttribute("currentUser");
        req.setAttribute("profiles", profileDAO.getByUserId(user.getId()));
        req.setAttribute("todayStr", util.Validation.today().toString());
        req.getRequestDispatcher("/views/patient/profiles.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        User user = (User) req.getSession().getAttribute("currentUser");
        String action = req.getParameter("action");
        try {
            boolean ok;
            if ("delete".equals(action)) {
                int id = Integer.parseInt(req.getParameter("id"));
                ok = profileDAO.delete(id, user.getId());
                if (!ok) {
                    req.setAttribute("error", "Không thể xóa hồ sơ này (hồ sơ Bản thân hoặc hồ sơ đã có lịch hẹn khám không được xóa).");
                    doGet(req, resp);
                    return;
                }
            } else {
                PatientProfile p = new PatientProfile();
                p.setUserId(user.getId());
                p.setFullName(util.Validation.text(req.getParameter("fullName"), "Họ và tên", 100));
                p.setRelationship(req.getParameter("relationship"));
                p.setGender(req.getParameter("gender"));
                if (!java.util.Set.of("SELF", "PARENT", "CHILD", "SPOUSE", "OTHER").contains(p.getRelationship() == null ? "" : p.getRelationship())
                        || !java.util.Set.of("MALE", "FEMALE", "OTHER").contains(p.getGender() == null ? "" : p.getGender())) {
                    throw new IllegalArgumentException("Thông tin mối quan hệ hoặc giới tính chưa hợp lệ.");
                }
                String dobStr = req.getParameter("dob");
                if (dobStr != null && !dobStr.isBlank()) {
                    p.setDob(java.sql.Date.valueOf(dobStr));
                    if (p.getDob().toLocalDate().isAfter(util.Validation.today())) {
                        throw new IllegalArgumentException("Ngày sinh không được lớn hơn ngày hiện tại.");
                    }
                }
                p.setPhone(util.Validation.phone(req.getParameter("phone")));
                p.setIdCard(util.Validation.optional(req.getParameter("idCard"), "Số CCCD", 20));
                p.setMedicalHistory(util.Validation.optional(req.getParameter("medicalHistory"), "Tiền sử bệnh", 4000));
                ok = profileDAO.create(p);
            }
            resp.sendRedirect(req.getContextPath() + "/patient/profiles?" + (ok ? "ok=1" : "failed=1"));
        } catch (IllegalArgumentException e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
        }
    }
}
