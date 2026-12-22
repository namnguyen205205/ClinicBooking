package filter;

import jakarta.servlet.*;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.Set;

/** Declared first in web.xml so encoding and CSRF run before authentication. */
public class SecurityFilter implements Filter {
    private static final SecureRandom RANDOM = new SecureRandom();
    private static final Set<String> SAFE_METHODS = Set.of("GET", "HEAD", "OPTIONS");

    public static String newToken() {
        byte[] bytes = new byte[32];
        RANDOM.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;
        req.setCharacterEncoding("UTF-8");
        res.setCharacterEncoding("UTF-8");
        res.setHeader("X-Content-Type-Options", "nosniff");
        res.setHeader("X-Frame-Options", "DENY");
        res.setHeader("Referrer-Policy", "no-referrer");
        res.setHeader("Content-Security-Policy", "frame-ancestors 'none'; object-src 'none'; base-uri 'self'");
        String path = req.getServletPath();
        // Views may be forwarded/included by controllers, never requested directly.
        if (path.startsWith("/views/")) {
            res.sendError(404);
            return;
        }
        if (!path.startsWith("/assets/")) {
            res.setHeader("Cache-Control", "no-store");
            HttpSession session = req.getSession();
            String token;
            synchronized (session) {
                token = (String) session.getAttribute("csrfToken");
                if (token == null) {
                    token = newToken();
                    session.setAttribute("csrfToken", token);
                }
            }
            if (!SAFE_METHODS.contains(req.getMethod()) && !token.equals(req.getParameter("csrfToken"))) {
                res.sendError(403, "Phiên biểu mẫu hết hạn. Vui lòng tải lại trang rồi thử lại.");
                return;
            }
        }
        try {
            chain.doFilter(req, res);
        } catch (IllegalArgumentException e) {
            if (res.isCommitted()) throw e;
            res.sendError(400, "Dữ liệu nhập không hợp lệ. Vui lòng kiểm tra biểu mẫu.");
        }
    }
}
