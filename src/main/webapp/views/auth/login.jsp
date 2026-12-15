<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Đăng nhập - ClinicCare"/></jsp:include>

<div class="row justify-content-center my-4">
    <div class="col-md-5 col-lg-4">
        <div class="card shadow-sm">
            <div class="card-body p-4">
                <div class="text-center mb-4">
                    <div class="brand-icon mx-auto mb-2" style="width: 48px; height: 48px; font-size: 1.5rem;">
                        <i class="bi bi-heart-pulse-fill"></i>
                    </div>
                    <h4 class="fw-bold mb-1">Chào mừng trở lại</h4>
                    <p class="text-muted small mb-0">Đăng nhập hệ thống ClinicCare</p>
                </div>

                <c:if test="${param.registered == '1'}">
                    <div class="alert alert-success small">Đăng ký thành công! Vui lòng đăng nhập.</div>
                </c:if>
                <c:if test="${not empty error}">
                    <div class="alert alert-danger small"><c:out value="${error}"/></div>
                </c:if>

                <form action="${pageContext.request.contextPath}/login" method="post">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Email</label>
                        <input type="email" name="email" class="form-control" required placeholder="patient@clinic.vn">
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Mật khẩu</label>
                        <input type="password" name="password" class="form-control" required placeholder="••••••••">
                    </div>
                    <button type="submit" class="btn btn-primary w-100 py-2">Đăng nhập</button>
                </form>

                <div class="mt-4 p-3 rounded-3 small" style="background-color: #f0fdfa; border: 1px solid #ccfbf1;">
                    <div class="fw-bold text-primary mb-1"><i class="bi bi-info-circle me-1"></i>Tài khoản test (Pass: <code>123456</code>)</div>
                    <div class="text-muted">• Bệnh nhân: <code>patient@clinic.vn</code></div>
                    <div class="text-muted">• Bác sĩ: <code>bs.an@clinic.vn</code></div>
                    <div class="text-muted">• Admin: <code>admin@clinic.vn</code></div>
                </div>

                <p class="text-center mt-3 mb-0 small text-muted">
                    Chưa có tài khoản? <a href="${pageContext.request.contextPath}/register" class="fw-semibold text-decoration-none">Đăng ký ngay</a>
                </p>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
