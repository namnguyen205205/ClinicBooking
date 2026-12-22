<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Đăng nhập · Phòng khám Minh Tâm"/></jsp:include>

<div class="row justify-content-center my-3">
    <div class="col-md-6 col-lg-4">
        <div class="card p-4">
            <h1 class="h5 fw-bold mb-1" style="color:#143247;">Đăng nhập hệ thống</h1>
            <p class="text-muted small mb-3">Dành cho bệnh nhân đặt khám và nhân sự phòng khám</p>

            <c:if test="${param.registered == '1'}">
                <div class="alert alert-success small py-2">Đã tạo tài khoản thành công. Mời bạn đăng nhập.</div>
            </c:if>
            <c:if test="${not empty error}">
                <div class="alert alert-danger small py-2"><c:out value="${error}"/></div>
            </c:if>

            <form action="${pageContext.request.contextPath}/login" method="post" id="loginForm">
                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                <div class="mb-3">
                    <label class="form-label" for="loginEmail">Địa chỉ Email</label>
                    <input autocomplete="username" type="email" id="loginEmail" name="email" class="form-control" required placeholder="vidu@gmail.com">
                </div>
                <div class="mb-3">
                    <label class="form-label" for="loginPass">Mật khẩu</label>
                    <input autocomplete="current-password" type="password" id="loginPass" name="password" class="form-control" required>
                </div>
                <button type="submit" class="btn btn-primary w-100">Đăng nhập</button>
            </form>

            <p class="text-center mt-3 mb-0 small text-muted">
                Chưa có tài khoản bệnh nhân?
                <a href="${pageContext.request.contextPath}/register" class="fw-semibold text-decoration-none">Đăng ký tại đây</a>
            </p>

            <details class="mt-3 pt-2 border-top small text-muted">
                <summary class="fw-medium" style="cursor:pointer;">Tài khoản mẫu (phục vụ chấm đồ án)</summary>
                <div class="mt-2 d-flex flex-column gap-1">
                    <button type="button" class="btn btn-sm btn-outline-secondary text-start" onclick="fillDemo('patient@clinic.vn')">
                        Bệnh nhân: <code>patient@clinic.vn</code> / <code>123456</code>
                    </button>
                    <button type="button" class="btn btn-sm btn-outline-secondary text-start" onclick="fillDemo('bs.an@clinic.vn')">
                        Bác sĩ Nội: <code>bs.an@clinic.vn</code> / <code>123456</code>
                    </button>
                    <button type="button" class="btn btn-sm btn-outline-secondary text-start" onclick="fillDemo('admin@clinic.vn')">
                        Lễ tân / Quản trị: <code>admin@clinic.vn</code> / <code>123456</code>
                    </button>
                </div>
            </details>
        </div>
    </div>
</div>

<script>
    function fillDemo(email) {
        document.getElementById('loginEmail').value = email;
        document.getElementById('loginPass').value = '123456';
    }
</script>

<jsp:include page="/views/common/footer.jsp"/>
