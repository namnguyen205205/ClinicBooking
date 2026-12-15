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
        req.setAttribute("selectedStatus", status);
        req.setAttribute("appointments", appointmentDAO.getAll(status));
        req.getRequestDispatcher("/views/admin/appointments.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        String status = req.getParameter("status");
        appointmentDAO.updateStatusByAdmin(id, status);
        resp.sendRedirect(req.getContextPath() + "/admin/appointments?updated=1");
    }
}
