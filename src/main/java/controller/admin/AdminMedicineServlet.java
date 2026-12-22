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
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String action = req.getParameter("action");
        try {
            boolean ok;
            if ("delete".equals(action)) {
                ok = medicineDAO.delete(Integer.parseInt(req.getParameter("id")));
            } else if ("update".equals(action)) {
                ok = medicineDAO.updateStockAndPrice(
                    Integer.parseInt(req.getParameter("id")),
                    util.Validation.nonNegative(req.getParameter("unitPrice"), 999999999999L),
                    (int) util.Validation.nonNegative(req.getParameter("stockQuantity"), 100000000)
                );
            } else {
                Medicine m = new Medicine();
                m.setCode(util.Validation.text(req.getParameter("code"), "Mã thuốc", 30).toUpperCase());
                m.setName(util.Validation.text(req.getParameter("name"), "Tên thuốc", 150));
                m.setUnit(util.Validation.text(req.getParameter("unit"), "Đơn vị tính", 30));
                m.setUnitPrice(util.Validation.nonNegative(req.getParameter("unitPrice"), 999999999999L));
                m.setStockQuantity((int) util.Validation.nonNegative(req.getParameter("stockQuantity"), 100000000));
                m.setDescription(util.Validation.optional(req.getParameter("description"), "Ghi chú công dụng", 255));
                ok = medicineDAO.create(m);
                if (!ok) {
                    req.setAttribute("error", "Mã thuốc " + m.getCode() + " đã tồn tại trong danh mục.");
                    doGet(req, resp);
                    return;
                }
            }
            resp.sendRedirect(req.getContextPath() + "/admin/medicines?" + (ok ? "ok=1" : "failed=1"));
        } catch (IllegalArgumentException e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
        }
    }
}
