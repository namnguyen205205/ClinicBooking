package controller.admin;

import dal.DoctorDAO;
import dal.SpecialtyDAO;
import dal.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/admin/doctors")
public class AdminDoctorServlet extends HttpServlet {
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final SpecialtyDAO specialtyDAO = new SpecialtyDAO();
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("doctors", doctorDAO.getAll());
        req.setAttribute("specialties", specialtyDAO.getAllActive());
        req.getRequestDispatcher("/views/admin/doctors.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        try {
            boolean ok;
            if ("delete".equals(action)) {
                ok = doctorDAO.deactivateDoctor(Integer.parseInt(req.getParameter("id")));
            } else {
                String email = util.Validation.email(req.getParameter("email"));
                if (userDAO.emailExists(email)) {
                    req.setAttribute("error", "Email " + email + " đã tồn tại trên hệ thống.");
                    doGet(req, resp);
                    return;
                }
                util.PasswordUtil.validateNew(req.getParameter("password"));
                ok = doctorDAO.createDoctorAccount(
                    util.Validation.text(req.getParameter("fullName"), "Họ tên bác sĩ", 100),
                    email,
                    req.getParameter("password"),
                    util.Validation.phone(req.getParameter("phone")),
                    Integer.parseInt(req.getParameter("specialtyId")),
                    util.Validation.text(req.getParameter("degree"), "Học vị", 100),
                    (int) util.Validation.nonNegative(req.getParameter("experienceYears"), 80),
                    util.Validation.nonNegative(req.getParameter("consultationFee"), 999999999999L),
                    util.Validation.text(req.getParameter("roomNumber"), "Phòng khám", 20),
                    util.Validation.optional(req.getParameter("bio"), "Giới thiệu chuyên môn", 4000)
                );
            }
            resp.sendRedirect(req.getContextPath() + "/admin/doctors?" + (ok ? "ok=1" : "failed=1"));
        } catch (IllegalArgumentException e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
        }
    }
}
