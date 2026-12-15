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
        req.getRequestDispatcher("/views/patient/profiles.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        User user = (User) req.getSession().getAttribute("currentUser");
        String action = req.getParameter("action");

        if ("delete".equals(action)) {
            int id = Integer.parseInt(req.getParameter("id"));
            profileDAO.delete(id, user.getId());
        } else {
            PatientProfile p = new PatientProfile();
            p.setUserId(user.getId());
            p.setFullName(req.getParameter("fullName"));
            p.setRelationship(req.getParameter("relationship"));
            p.setGender(req.getParameter("gender"));
            String dobStr = req.getParameter("dob");
            if (dobStr != null && !dobStr.isBlank()) {
                p.setDob(java.sql.Date.valueOf(dobStr));
            }
            p.setPhone(req.getParameter("phone"));
            p.setIdCard(req.getParameter("idCard"));
            p.setMedicalHistory(req.getParameter("medicalHistory"));
            profileDAO.create(p);
        }
        resp.sendRedirect(req.getContextPath() + "/patient/profiles?ok=1");
    }
}
