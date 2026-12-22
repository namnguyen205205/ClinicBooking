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
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        try {
            boolean ok;
            if ("delete".equals(action)) {
                ok = specialtyDAO.delete(Integer.parseInt(req.getParameter("id")));
            } else if ("update".equals(action)) {
                ok = specialtyDAO.update(
                    Integer.parseInt(req.getParameter("id")),
                    util.Validation.text(req.getParameter("name"), "Tên chuyên khoa", 100),
                    util.Validation.optional(req.getParameter("description"), "Mô tả", 4000)
                );
            } else {
                String name = util.Validation.text(req.getParameter("name"), "Tên chuyên khoa", 100);
                ok = specialtyDAO.create(name, util.Validation.optional(req.getParameter("description"), "Mô tả", 4000));
                if (!ok) {
                    req.setAttribute("error", "Chuyên khoa \"" + name + "\" đã tồn tại.");
                    doGet(req, resp);
                    return;
                }
            }
            resp.sendRedirect(req.getContextPath() + "/admin/specialties?" + (ok ? "ok=1" : "failed=1"));
        } catch (IllegalArgumentException e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
        }
    }
}
