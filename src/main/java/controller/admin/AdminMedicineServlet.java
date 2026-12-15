package controller.admin;

import dal.MedicineDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.Medicine;

import java.io.IOException;

@WebServlet("/admin/medicines")
public class AdminMedicineServlet extends HttpServlet {
    private final MedicineDAO medicineDAO = new MedicineDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setAttribute("medicines", medicineDAO.getAllActive());
        req.getRequestDispatcher("/views/admin/medicines.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        if ("delete".equals(action)) {
            medicineDAO.delete(Integer.parseInt(req.getParameter("id")));
        } else if ("update".equals(action)) {
            medicineDAO.updateStockAndPrice(
                Integer.parseInt(req.getParameter("id")),
                Long.parseLong(req.getParameter("unitPrice")),
                Integer.parseInt(req.getParameter("stockQuantity"))
            );
        } else {
            Medicine m = new Medicine();
            m.setCode(req.getParameter("code"));
            m.setName(req.getParameter("name"));
            m.setUnit(req.getParameter("unit"));
            m.setUnitPrice(Long.parseLong(req.getParameter("unitPrice")));
            m.setStockQuantity(Integer.parseInt(req.getParameter("stockQuantity")));
            m.setDescription(req.getParameter("description"));
            medicineDAO.create(m);
        }
        resp.sendRedirect(req.getContextPath() + "/admin/medicines?ok=1");
    }
}
