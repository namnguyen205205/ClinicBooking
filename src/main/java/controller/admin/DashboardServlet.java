package controller.admin;

import com.google.gson.Gson;
import dal.InvoiceDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.util.Map;

@WebServlet("/admin/dashboard")
public class DashboardServlet extends HttpServlet {
    private final InvoiceDAO invoiceDAO = new InvoiceDAO();
    private final Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        Map<String, Object> summary = invoiceDAO.getDashboardSummary();
        Map<String, Long> revBySpec = invoiceDAO.getRevenueBySpecialty();
        Map<String, Integer> countByStatus = invoiceDAO.getAppointmentCountByStatus();

        req.setAttribute("summary", summary);
        req.setAttribute("specLabelsJson", gson.toJson(revBySpec.keySet()));
        req.setAttribute("specValuesJson", gson.toJson(revBySpec.values()));
        req.setAttribute("statusLabelsJson", gson.toJson(countByStatus.keySet()));
        req.setAttribute("statusValuesJson", gson.toJson(countByStatus.values()));
        req.getRequestDispatcher("/views/admin/dashboard.jsp").forward(req, resp);
    }
}
