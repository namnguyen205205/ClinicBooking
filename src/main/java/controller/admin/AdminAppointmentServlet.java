package controller.admin;

import dal.AppointmentDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/admin/appointments")
public class AdminAppointmentServlet extends HttpServlet {
    private final AppointmentDAO appointmentDAO = new AppointmentDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String status = req.getParameter("status");
        String keyword = req.getParameter("keyword");
        String dateStr = req.getParameter("date");
        java.sql.Date filterDate = null;
        try {
            if (dateStr != null && !dateStr.isBlank()) {
                filterDate = java.sql.Date.valueOf(dateStr);
            }
        } catch (Exception ignored) {}

        req.setAttribute("selectedStatus", status);
        req.setAttribute("keyword", keyword);
        req.setAttribute("selectedDate", filterDate != null ? filterDate.toString() : "");
        req.setAttribute("todayStr", util.Validation.today().toString());
        req.setAttribute("appointments", appointmentDAO.searchAdmin(status, keyword, filterDate));
        req.getRequestDispatcher("/views/admin/appointments.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try {
            int id = Integer.parseInt(req.getParameter("id"));
            String status = req.getParameter("status");
            boolean ok = appointmentDAO.updateStatusByAdmin(id, status);
            resp.sendRedirect(req.getContextPath() + "/admin/appointments?" + (ok ? "updated=1" : "failed=1"));
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/admin/appointments?failed=1");
        }
    }
}
