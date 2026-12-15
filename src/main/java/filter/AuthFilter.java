package filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.*;
import model.User;

import java.io.IOException;

@WebFilter(urlPatterns = {"/admin/*", "/doctor/*", "/patient/*"})
public class AuthFilter implements Filter {
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;
        req.setCharacterEncoding("UTF-8");
        res.setCharacterEncoding("UTF-8");

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("currentUser") : null;
        String ctx = req.getContextPath();

        if (user == null) {
            res.sendRedirect(ctx + "/login");
            return;
        }

        String uri = req.getRequestURI();
        if (uri.startsWith(ctx + "/admin") && !"ADMIN".equals(user.getRole())) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN, "Chi Quan tri vien moi duoc phep truy cap!");
            return;
        }
        if (uri.startsWith(ctx + "/doctor") && !"DOCTOR".equals(user.getRole())) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN, "Trang nay chi danh cho Bac si!");
            return;
        }
        if (uri.startsWith(ctx + "/patient") && !"PATIENT".equals(user.getRole())) {
            res.sendError(HttpServletResponse.SC_FORBIDDEN, "Trang nay chi danh cho Benh nhan!");
            return;
        }

        chain.doFilter(request, response);
    }
}
