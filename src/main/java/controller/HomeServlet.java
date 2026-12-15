package controller;

import dal.DoctorDAO;
import dal.ServiceDAO;
import dal.SpecialtyDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/home")
public class HomeServlet extends HttpServlet {
    private final SpecialtyDAO specialtyDAO = new SpecialtyDAO();
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final ServiceDAO serviceDAO = new ServiceDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("specialties", specialtyDAO.getAllActive());
        req.setAttribute("doctors", doctorDAO.search(null, null, null, 1, 4));
        req.setAttribute("services", serviceDAO.getAllActive());
        req.getRequestDispatcher("/views/public/home.jsp").forward(req, resp);
    }
}
