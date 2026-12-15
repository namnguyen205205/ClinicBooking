<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${param.title != null ? param.title : 'ClinicCare - Phòng Khám Đa Khoa'}</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/style.css?v=2" rel="stylesheet">
</head>
<body class="d-flex flex-column min-vh-100">
<nav class="navbar navbar-expand-lg navbar-clinic sticky-top">
    <div class="container">
        <a class="navbar-brand" href="${pageContext.request.contextPath}/home">
            <span class="brand-icon"><i class="bi bi-heart-pulse-fill"></i></span>
            <span>Clinic<span class="text-primary">Care</span></span>
        </a>
        <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="mainNav">
            <ul class="navbar-nav me-auto ms-lg-3 gap-1">
                <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/home">Trang chủ</a></li>
                <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/doctors">Đội ngũ Bác sĩ</a></li>

                <c:if test="${sessionScope.currentUser.role == 'PATIENT'}">
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/patient/booking">Đặt lịch khám</a></li>
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/patient/appointments">Lịch hẹn</a></li>
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/patient/profiles">Hồ sơ người thân</a></li>
                </c:if>

                <c:if test="${sessionScope.currentUser.role == 'DOCTOR'}">
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/doctor/schedule">Lịch hôm nay</a></li>
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/doctor/schedule?all=1">Tất cả lịch khám</a></li>
                </c:if>

                <c:if test="${sessionScope.currentUser.role == 'ADMIN'}">
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/admin/dashboard">Dashboard</a></li>
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/admin/checkin">Check-in QR</a></li>
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/admin/appointments">Lịch hẹn</a></li>
                    <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/admin/invoices">Hóa đơn & VietQR</a></li>
                    <li class="nav-item dropdown">
                        <a class="nav-link dropdown-toggle" href="#" role="button" data-bs-toggle="dropdown">Danh mục</a>
                        <ul class="dropdown-menu shadow-sm border-0 rounded-3">
                            <li><a class="dropdown-item" href="${pageContext.request.contextPath}/admin/doctors"><i class="bi bi-person-badge me-2 text-primary"></i>Quản lý Bác sĩ</a></li>
                            <li><a class="dropdown-item" href="${pageContext.request.contextPath}/admin/specialties"><i class="bi bi-grid me-2 text-primary"></i>Quản lý Chuyên khoa</a></li>
                            <li><a class="dropdown-item" href="${pageContext.request.contextPath}/admin/medicines"><i class="bi bi-capsule me-2 text-primary"></i>Quản lý Kho thuốc</a></li>
                        </ul>
                    </li>
                </c:if>
            </ul>
            <div class="d-flex align-items-center gap-2 mt-2 mt-lg-0">
                <c:choose>
                    <c:when test="${not empty sessionScope.currentUser}">
                        <span class="user-pill">
                            <i class="bi bi-person-circle me-1"></i>
                            <c:out value="${sessionScope.currentUser.fullName}"/>
                            <span class="badge bg-primary text-white ms-1">${sessionScope.currentUser.role}</span>
                        </span>
                        <a class="btn btn-sm btn-outline-secondary" href="${pageContext.request.contextPath}/logout">
                            <i class="bi bi-box-arrow-right"></i> Thoát
                        </a>
                    </c:when>
                    <c:otherwise>
                        <a class="btn btn-sm btn-outline-primary px-3" href="${pageContext.request.contextPath}/login">Đăng nhập</a>
                        <a class="btn btn-sm btn-primary px-3" href="${pageContext.request.contextPath}/register">Đăng ký</a>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</nav>
<main class="container py-4 flex-grow-1">
