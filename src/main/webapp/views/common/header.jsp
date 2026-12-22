<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="currentRole" value="${sessionScope.currentUser != null ? sessionScope.currentUser.role : ''}"/>
<c:set var="isStaffView" value="${currentRole == 'ADMIN' || currentRole == 'DOCTOR'}"/>
<c:set var="reqUri" value="${pageContext.request.requestURI}"/>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><c:out value="${param.title != null ? param.title : 'Phòng khám Đa khoa Minh Tâm'}"/></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/style.css?v=4" rel="stylesheet">
</head>
<body class="d-flex flex-column min-vh-100">
<a href="#main-content" class="visually-hidden-focusable p-2">Chuyển đến nội dung chính</a>

<c:if test="${!isStaffView}">
    <div class="clinic-topbar no-print">
        <div class="container d-flex flex-wrap justify-content-between align-items-center gap-2">
            <div>
                <i class="bi bi-geo-alt me-1"></i>128 Nguyễn Thị Minh Khai, Quận 3, TP.HCM
                <span class="mx-2 opacity-50">|</span>
                <i class="bi bi-clock me-1"></i>Thứ 2 - Thứ 7: Sáng 08:00 - 11:00, Chiều 13:30 - 16:30
            </div>
            <div>
                Hỗ trợ đặt khám: <b>(028) 3822 6868</b>
            </div>
        </div>
    </div>
</c:if>

<nav class="navbar navbar-expand-lg ${isStaffView ? 'navbar-staff navbar-dark' : 'navbar-clinic'} sticky-top no-print">
    <div class="container">
        <a class="navbar-brand d-flex align-items-center gap-2 text-decoration-none"
           href="${pageContext.request.contextPath}${currentRole == 'ADMIN' ? '/admin/dashboard' : (currentRole == 'DOCTOR' ? '/doctor/schedule' : '/home')}">
            <span class="brand-mark">+</span>
            <span>
                <span class="brand-text-main">Phòng khám Minh Tâm</span>
                <span class="brand-text-sub">
                    <c:choose>
                        <c:when test="${currentRole == 'ADMIN'}">Phân hệ Tiếp đón & Quản trị</c:when>
                        <c:when test="${currentRole == 'DOCTOR'}">Bàn khám Bác sĩ chuyên khoa</c:when>
                        <c:otherwise>Đăng ký khám bệnh trực tuyến</c:otherwise>
                    </c:choose>
                </span>
            </span>
        </a>

        <button class="navbar-toggler border-0" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav"
                aria-controls="mainNav" aria-expanded="false" aria-label="Mở menu">
            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse" id="mainNav">
            <ul class="navbar-nav me-auto ms-lg-4 gap-1">
                <c:choose>
                    <c:when test="${currentRole == 'ADMIN'}">
                        <li class="nav-item">
                            <a class="nav-link ${fn:contains(reqUri, '/admin/dashboard') ? 'active' : ''}"
                               href="${pageContext.request.contextPath}/admin/dashboard">Tổng quan</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link ${fn:contains(reqUri, '/admin/checkin') ? 'active' : ''}"
                               href="${pageContext.request.contextPath}/admin/checkin">Quầy tiếp đón</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link ${fn:contains(reqUri, '/admin/appointments') ? 'active' : ''}"
                               href="${pageContext.request.contextPath}/admin/appointments">Sổ lịch hẹn</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link ${fn:contains(reqUri, '/admin/invoices') ? 'active' : ''}"
                               href="${pageContext.request.contextPath}/admin/invoices">Viện phí & Thu ngân</a>
                        </li>
                        <li class="nav-item dropdown">
                            <a class="nav-link dropdown-toggle ${fn:contains(reqUri, '/admin/doctors') || fn:contains(reqUri, '/admin/specialties') || fn:contains(reqUri, '/admin/medicines') ? 'active' : ''}"
                               href="#" role="button" data-bs-toggle="dropdown">Danh mục</a>
                            <ul class="dropdown-menu shadow-sm">
                                <li><a class="dropdown-item" href="${pageContext.request.contextPath}/admin/doctors">Bác sĩ chuyên khoa</a></li>
                                <li><a class="dropdown-item" href="${pageContext.request.contextPath}/admin/specialties">Chuyên khoa</a></li>
                                <li><a class="dropdown-item" href="${pageContext.request.contextPath}/admin/medicines">Danh mục thuốc</a></li>
                                <li><hr class="dropdown-divider"></li>
                                <li><a class="dropdown-item" href="${pageContext.request.contextPath}/home">Xem cổng Bệnh nhân</a></li>
                            </ul>
                        </li>
                    </c:when>

                    <c:when test="${currentRole == 'DOCTOR'}">
                        <li class="nav-item">
                            <a class="nav-link ${fn:contains(reqUri, '/doctor/schedule') && param.all != '1' ? 'active' : ''}"
                               href="${pageContext.request.contextPath}/doctor/schedule">Danh sách khám theo ngày</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link ${param.all == '1' ? 'active' : ''}"
                               href="${pageContext.request.contextPath}/doctor/schedule?all=1">Lịch sử ca khám</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link" href="${pageContext.request.contextPath}/doctors">Tra cứu đồng nghiệp</a>
                        </li>
                    </c:when>

                    <c:otherwise>
                        <li class="nav-item">
                            <a class="nav-link ${fn:contains(reqUri, '/home') ? 'active' : ''}"
                               href="${pageContext.request.contextPath}/home">Trang chủ</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link ${fn:contains(reqUri, '/doctor') ? 'active' : ''}"
                               href="${pageContext.request.contextPath}/doctors">Bác sĩ & Chuyên khoa</a>
                        </li>
                        <li class="nav-item">
                            <a class="nav-link ${fn:contains(reqUri, '/patient/booking') ? 'active' : ''}"
                               href="${pageContext.request.contextPath}/patient/booking">Đặt lịch khám</a>
                        </li>
                        <c:if test="${currentRole == 'PATIENT'}">
                            <li class="nav-item">
                                <a class="nav-link ${fn:contains(reqUri, '/patient/appointments') || fn:contains(reqUri, '/patient/record') ? 'active' : ''}"
                                   href="${pageContext.request.contextPath}/patient/appointments">Phiếu hẹn của tôi</a>
                            </li>
                            <li class="nav-item">
                                <a class="nav-link ${fn:contains(reqUri, '/patient/profiles') ? 'active' : ''}"
                                   href="${pageContext.request.contextPath}/patient/profiles">Hồ sơ người khám</a>
                            </li>
                        </c:if>
                    </c:otherwise>
                </c:choose>
            </ul>

            <div class="d-flex align-items-center gap-2 mt-2 mt-lg-0">
                <c:choose>
                    <c:when test="${not empty sessionScope.currentUser}">
                        <span class="user-chip">
                            <i class="bi bi-person"></i>
                            <span><c:out value="${sessionScope.currentUser.fullName}"/></span>
                            <small class="opacity-75">
                                (<c:choose>
                                    <c:when test="${currentRole == 'ADMIN'}">Quản trị</c:when>
                                    <c:when test="${currentRole == 'DOCTOR'}">Bác sĩ</c:when>
                                    <c:otherwise>Bệnh nhân</c:otherwise>
                                </c:choose>)
                            </small>
                        </span>
                        <form action="${pageContext.request.contextPath}/logout" method="post" class="m-0">
                            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                            <button class="btn btn-sm ${isStaffView ? 'btn-outline-light' : 'btn-outline-secondary'}" type="submit">
                                Đăng xuất
                            </button>
                        </form>
                    </c:when>
                    <c:otherwise>
                        <a class="btn btn-sm btn-outline-primary" href="${pageContext.request.contextPath}/login">Đăng nhập</a>
                        <a class="btn btn-sm btn-primary" href="${pageContext.request.contextPath}/register">Đăng ký</a>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</nav>

<main id="main-content" class="container py-4 flex-grow-1">
<c:if test="${param.failed == '1'}">
    <div class="alert alert-danger" role="alert">
        Chưa thực hiện được thao tác. Dữ liệu có thể đã thay đổi hoặc đang được sử dụng, vui lòng kiểm tra lại.
    </div>
</c:if>
