package controller.admin;

import dal.DoctorDAO;
import dal.SpecialtyDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/admin/doctors")
public class AdminDoctorServlet extends HttpServlet {
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final SpecialtyDAO specialtyDAO = new SpecialtyDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("doctors", doctorDAO.getAll());
        req.setAttribute("specialties", specialtyDAO.getAllActive());
        req.getRequestDispatcher("/views/admin/doctors.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        if ("delete".equals(action)) {
            doctorDAO.deactivateDoctor(Integer.parseInt(req.getParameter("id")));
        } else {
            doctorDAO.createDoctorAccount(
                req.getParameter("fullName"),
                req.getParameter("email"),
                req.getParameter("password"),
                req.getParameter("phone"),
                Integer.parseInt(req.getParameter("specialtyId")),
                req.getParameter("degree"),
                Integer.parseInt(req.getParameter("experienceYears")),
                Long.parseLong(req.getParameter("consultationFee")),
                req.getParameter("roomNumber"),
                req.getParameter("bio")
            );
        }
        resp.sendRedirect(req.getContextPath() + "/admin/doctors?ok=1");
    }
}
