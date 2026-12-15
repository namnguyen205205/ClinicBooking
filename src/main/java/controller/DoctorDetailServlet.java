package controller;

import dal.DoctorDAO;
import dal.ReviewDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.Doctor;

import java.io.IOException;

@WebServlet("/doctor-detail")
public class DoctorDetailServlet extends HttpServlet {
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final ReviewDAO reviewDAO = new ReviewDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            int id = Integer.parseInt(req.getParameter("id"));
            Doctor doctor = doctorDAO.getById(id);
            if (doctor == null) {
                resp.sendRedirect(req.getContextPath() + "/doctors");
                return;
            }
            req.setAttribute("doctor", doctor);
            req.setAttribute("reviews", reviewDAO.getByDoctorId(id));
            req.getRequestDispatcher("/views/public/doctor-detail.jsp").forward(req, resp);
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/doctors");
        }
    }
}
