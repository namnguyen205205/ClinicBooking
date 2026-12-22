package controller.admin;

import dal.InvoiceDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;

@WebServlet("/admin/invoices")
public class AdminInvoiceServlet extends HttpServlet {
    private final InvoiceDAO invoiceDAO = new InvoiceDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("invoices", invoiceDAO.getAll());
        req.getRequestDispatcher("/views/admin/invoices.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int id = Integer.parseInt(req.getParameter("id"));
        String method = req.getParameter("paymentMethod");
        if (method == null || method.isBlank()) method = "CASH";
        boolean ok = invoiceDAO.markPaid(id, method);
        resp.sendRedirect(req.getContextPath() + "/admin/invoices?" + (ok ? "paid=1" : "failed=1"));
    }
}
