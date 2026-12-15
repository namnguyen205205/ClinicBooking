package controller.admin;

import dal.SpecialtyDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/admin/specialties")
public class AdminSpecialtyServlet extends HttpServlet {
    private final SpecialtyDAO specialtyDAO = new SpecialtyDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("specialties", specialtyDAO.getAllActive());
        req.getRequestDispatcher("/views/admin/specialties.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        if ("delete".equals(action)) {
            specialtyDAO.delete(Integer.parseInt(req.getParameter("id")));
        } else if ("update".equals(action)) {
            specialtyDAO.update(
                Integer.parseInt(req.getParameter("id")),
                req.getParameter("name"),
                req.getParameter("description")
            );
        } else {
            specialtyDAO.create(req.getParameter("name"), req.getParameter("description"));
        }
        resp.sendRedirect(req.getContextPath() + "/admin/specialties?ok=1");
    }
}
