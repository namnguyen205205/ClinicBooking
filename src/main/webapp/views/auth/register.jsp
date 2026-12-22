<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Đăng ký tài khoản · Phòng khám Minh Tâm"/></jsp:include>

<div class="row justify-content-center my-3">
    <div class="col-md-7 col-lg-5">
        <div class="card p-4">
            <h1 class="h5 fw-bold mb-1" style="color:#143247;">Đăng ký tài khoản Bệnh nhân</h1>
            <p class="text-muted small mb-3">Sau khi đăng ký, bạn có thể đặt lịch cho bản thân và thêm hồ sơ người nhà</p>

            <c:if test="${not empty error}">
                <div class="alert alert-danger small py-2"><c:out value="${error}"/></div>
            </c:if>

            <form action="${pageContext.request.contextPath}/register" method="post">
                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                <div class="mb-3">
                    <label class="form-label">Họ và tên</label>
                    <input type="text" name="fullName" class="form-control" required placeholder="Nhập đúng họ tên trên giấy tờ">
                </div>
                <div class="row g-2 mb-3">
                    <div class="col-sm-7">
                        <label class="form-label">Email liên hệ</label>
                        <input type="email" name="email" class="form-control" required placeholder="email@domain.com">
                    </div>
                    <div class="col-sm-5">
                        <label class="form-label">Số điện thoại</label>
                        <input type="text" name="phone" class="form-control" required placeholder="09xxxxxxxx">
                    </div>
                </div>
                <div class="row g-2 mb-3">
                    <div class="col-sm-6">
                        <label class="form-label">Mật khẩu (tối thiểu 8 ký tự)</label>
                        <input type="password" name="password" class="form-control" required minlength="8">
                    </div>
                    <div class="col-sm-6">
                        <label class="form-label">Nhập lại mật khẩu</label>
                        <input type="password" name="confirmPassword" class="form-control" required minlength="8">
                    </div>
                </div>
                <button type="submit" class="btn btn-primary w-100">Hoàn tất đăng ký</button>
            </form>

            <p class="text-center mt-3 mb-0 small text-muted">
                Đã có tài khoản? <a href="${pageContext.request.contextPath}/login" class="fw-semibold text-decoration-none">Đăng nhập</a>
            </p>
        </div>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
