package controller.patient;

import dal.ReviewDAO;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.User;

import java.io.IOException;

@WebServlet("/patient/review")
public class ReviewServlet extends HttpServlet {
    private final ReviewDAO reviewDAO = new ReviewDAO();

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        User user = (User) req.getSession().getAttribute("currentUser");
        try {
            int appointmentId = Integer.parseInt(req.getParameter("appointmentId"));
            int rating = Integer.parseInt(req.getParameter("rating"));
            if (rating < 1 || rating > 5) throw new IllegalArgumentException();
            String comment = util.Validation.optional(req.getParameter("comment"), "Nhận xét", 4000);
            boolean ok = reviewDAO.createForCompletedAppointment(appointmentId, user.getId(), rating, comment);
            resp.sendRedirect(req.getContextPath() + "/patient/appointments?" + (ok ? "reviewed=1" : "failed=1"));
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/patient/appointments");
        }
    }
}
