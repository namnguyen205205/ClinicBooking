package filter;

import jakarta.servlet.FilterChain;
import jakarta.servlet.http.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import static org.mockito.Mockito.*;
import static org.junit.jupiter.api.Assertions.*;

class SecurityFilterTest {
    HttpServletRequest req; HttpServletResponse res; HttpSession session; FilterChain chain;
    final SecurityFilter filter = new SecurityFilter();
    @BeforeEach void setup() {
        req = mock(HttpServletRequest.class); res = mock(HttpServletResponse.class);
        session = mock(HttpSession.class); chain = mock(FilterChain.class);
        when(req.getSession()).thenReturn(session);
        when(req.getServletPath()).thenReturn("/login");
        when(session.getAttribute("csrfToken")).thenReturn("test-token");
    }
    @Test void getPasses() throws Exception {
        when(req.getMethod()).thenReturn("GET"); filter.doFilter(req,res,chain);
        verify(chain).doFilter(req,res); verify(res).setHeader("Cache-Control", "no-store");
    }
    @Test void missingCsrfIsBlocked() throws Exception {
        when(req.getMethod()).thenReturn("POST"); filter.doFilter(req,res,chain);
        verify(res).sendError(eq(403), anyString()); verifyNoInteractions(chain);
    }
    @Test void wrongCsrfIsBlocked() throws Exception {
        when(req.getMethod()).thenReturn("POST"); when(req.getParameter("csrfToken")).thenReturn("wrong");
        filter.doFilter(req,res,chain); verify(res).sendError(eq(403), anyString()); verifyNoInteractions(chain);
    }
    @Test void validCsrfPasses() throws Exception {
        when(req.getMethod()).thenReturn("POST"); when(req.getParameter("csrfToken")).thenReturn("test-token");
        filter.doFilter(req,res,chain); verify(chain).doFilter(req,res);
    }
    @Test void directViewsAreNotPublic() throws Exception {
        when(req.getServletPath()).thenReturn("/views/admin/invoices.jsp");
        filter.doFilter(req,res,chain); verify(res).sendError(404); verifyNoInteractions(chain);
    }
    @Test void tokensAreSessionSpecific() { assertNotEquals(SecurityFilter.newToken(), SecurityFilter.newToken()); }
}
