<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Thông báo hệ thống · Phòng khám Minh Tâm</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/style.css?v=4" rel="stylesheet">
</head>
<body class="d-flex align-items-center min-vh-100 py-5">
<div class="container">
    <div class="row justify-content-center">
        <div class="col-md-6 col-lg-5">
            <div class="card p-4">
                <div class="small text-muted fw-semibold mb-1">PHÒNG KHÁM ĐA KHOA MINH TÂM</div>
                <h4 class="fw-bold mb-2" style="color:#143247;">Không thể truy cập trang này</h4>
                <p class="text-muted small mb-3">
                    Mã trạng thái: <b><c:out value="${requestScope['jakarta.servlet.error.status_code']}"/></b>.
                    Trang bạn yêu cầu không tồn tại, phiên làm việc đã hết hạn hoặc tài khoản hiện tại không có quyền thực hiện thao tác này.
                </p>
                <div class="d-flex gap-2">
                    <a href="${pageContext.request.contextPath}/home" class="btn btn-primary btn-sm">Về trang chủ</a>
                    <a href="${pageContext.request.contextPath}/login" class="btn btn-outline-secondary btn-sm">Đăng nhập lại</a>
                </div>
            </div>
        </div>
    </div>
</div>
</body>
</html>
