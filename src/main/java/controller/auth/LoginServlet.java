package controller.auth;

import dal.UserDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.User;

import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/views/auth/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String email;
        try { email = util.Validation.email(req.getParameter("email")); }
        catch (IllegalArgumentException e) {
            req.setAttribute("error", e.getMessage());
            doGet(req, resp);
            return;
        }
        String password = req.getParameter("password");

        User user = userDAO.login(email, password);
        if (user == null) {
            req.setAttribute("error", "Email hoặc mật khẩu không đúng (hoặc tài khoản đã bị khóa).");
            req.getRequestDispatcher("/views/auth/login.jsp").forward(req, resp);
            return;
        }

        HttpSession session = req.getSession();
        String afterLogin = (String) session.getAttribute("afterLoginPath");
        session.removeAttribute("afterLoginPath");
        req.changeSessionId();
        session.setAttribute("csrfToken", filter.SecurityFilter.newToken());
        session.setMaxInactiveInterval(30 * 60);
        session.setAttribute("currentUser", user);

        String ctx = req.getContextPath();
        switch (user.getRole()) {
            case "ADMIN" -> resp.sendRedirect(ctx + "/admin/dashboard");
            case "DOCTOR" -> resp.sendRedirect(ctx + "/doctor/schedule");
            default -> {
                if (afterLogin != null && afterLogin.startsWith("/patient/") && !afterLogin.contains("//")) {
                    resp.sendRedirect(ctx + afterLogin);
                } else {
                    resp.sendRedirect(ctx + "/home");
                }
            }
        }
    }
}
