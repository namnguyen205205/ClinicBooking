package controller;

import dal.DoctorDAO;
import dal.SpecialtyDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/doctors")
public class DoctorListServlet extends HttpServlet {
    private final DoctorDAO doctorDAO = new DoctorDAO();
    private final SpecialtyDAO specialtyDAO = new SpecialtyDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String keyword = req.getParameter("keyword");
        Integer specialtyId = parseIntOrNull(req.getParameter("specialtyId"));
        Long maxFee = parseLongOrNull(req.getParameter("maxFee"));
        int page = Math.max(1, parseIntOrDefault(req.getParameter("page"), 1));
        int pageSize = 6;

        int total = doctorDAO.countSearch(keyword, specialtyId, maxFee);
        int totalPages = Math.max(1, (int) Math.ceil((double) total / pageSize));

        req.setAttribute("doctors", doctorDAO.search(keyword, specialtyId, maxFee, page, pageSize));
        req.setAttribute("specialties", specialtyDAO.getAllActive());
        req.setAttribute("keyword", keyword);
        req.setAttribute("specialtyId", specialtyId);
        req.setAttribute("maxFee", maxFee);
        req.setAttribute("currentPage", page);
        req.setAttribute("totalPages", totalPages);
        req.getRequestDispatcher("/views/public/doctors.jsp").forward(req, resp);
    }

    private Integer parseIntOrNull(String s) {
        try { return (s != null && !s.isBlank()) ? Integer.parseInt(s) : null; } catch (Exception e) { return null; }
    }

    private Long parseLongOrNull(String s) {
        try { return (s != null && !s.isBlank()) ? Long.parseLong(s) : null; } catch (Exception e) { return null; }
    }

    private int parseIntOrDefault(String s, int def) {
        try { return (s != null && !s.isBlank()) ? Integer.parseInt(s) : def; } catch (Exception e) { return def; }
    }
}
