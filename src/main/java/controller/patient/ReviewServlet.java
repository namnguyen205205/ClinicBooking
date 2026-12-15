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
            int rating = Math.max(1, Math.min(5, Integer.parseInt(req.getParameter("rating"))));
            String comment = req.getParameter("comment");
            reviewDAO.createForCompletedAppointment(appointmentId, user.getId(), rating, comment);
            resp.sendRedirect(req.getContextPath() + "/patient/appointments?reviewed=1");
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/patient/appointments");
        }
    }
}
