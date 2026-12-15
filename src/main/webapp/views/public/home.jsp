<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Trang chủ - ClinicCare"/></jsp:include>

<div class="hero-banner p-4 p-lg-5 mb-5">
    <div class="row align-items-center g-4 position-relative" style="z-index: 1;">
        <div class="col-lg-7">
            <div class="hero-badge">
                <i class="bi bi-shield-check"></i> Phòng khám Đa khoa chuẩn số hóa
            </div>
            <h1 class="display-6 fw-bold mb-3">Chăm sóc sức khỏe chủ động — Đặt lịch khám trong 30 giây</h1>
            <p class="mb-4" style="color: rgba(255,255,255,0.88); font-size: 1.05rem;">
                Chọn đúng bác sĩ chuyên khoa, đặt khám hộ người thân, nhận mã QR Check-in và xem đơn thuốc PDF mọi lúc mọi nơi.
            </p>
            <div class="d-flex flex-wrap gap-2">
                <a href="${pageContext.request.contextPath}/patient/booking" class="btn btn-light text-primary fw-bold btn-lg px-4">
                    <i class="bi bi-calendar2-check me-1"></i> Đặt lịch khám ngay
                </a>
                <a href="${pageContext.request.contextPath}/doctors" class="btn btn-outline-light btn-lg px-4">
                    <i class="bi bi-search me-1"></i> Tìm Bác sĩ
                </a>
            </div>
        </div>
        <div class="col-lg-5">
            <div class="row g-3">
                <div class="col-6">
                    <div class="hero-stat-card">
                        <div class="fs-4 fw-bold">100%</div>
                        <div class="small" style="color: rgba(255,255,255,0.82);">Bác sĩ chuyên khoa giàu kinh nghiệm</div>
                    </div>
                </div>
                <div class="col-6">
                    <div class="hero-stat-card">
                        <div class="fs-4 fw-bold">QR Fast</div>
                        <div class="small" style="color: rgba(255,255,255,0.82);">Check-in cấp số thứ tự tự động</div>
                    </div>
                </div>
                <div class="col-6">
                    <div class="hero-stat-card">
                        <div class="fs-4 fw-bold">Gia đình</div>
                        <div class="small" style="color: rgba(255,255,255,0.82);">Hỗ trợ đặt khám hộ người thân</div>
                    </div>
                </div>
                <div class="col-6">
                    <div class="hero-stat-card">
                        <div class="fs-4 fw-bold">VietQR</div>
                        <div class="small" style="color: rgba(255,255,255,0.82);">Thanh toán & xuất đơn PDF nhanh</div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="section-title mb-0">Chuyên khoa nổi bật</h4>
</div>
<div class="row g-3 mb-5">
    <c:forEach var="sp" items="${specialties}">
        <div class="col-md-6 col-lg-3">
            <div class="card h-100 card-hover">
                <div class="card-body d-flex flex-column p-4">
                    <div class="specialty-icon"><i class="bi bi-hospital"></i></div>
                    <h5 class="fw-bold mb-2"><c:out value="${sp.name}"/></h5>
                    <p class="text-muted small flex-grow-1 mb-3"><c:out value="${sp.description}"/></p>
                    <div class="d-flex justify-content-between align-items-center pt-2 border-top">
                        <span class="badge bg-primary-subtle">${sp.doctorCount} bác sĩ</span>
                        <a href="${pageContext.request.contextPath}/doctors?specialtyId=${sp.id}" class="text-decoration-none fw-semibold small">
                            Xem bác sĩ <i class="bi bi-arrow-right"></i>
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </c:forEach>
</div>

<div class="d-flex justify-content-between align-items-center mb-3">
    <h4 class="section-title mb-0">Đội ngũ Bác sĩ tiêu biểu</h4>
    <a href="${pageContext.request.contextPath}/doctors" class="btn btn-sm btn-outline-primary">Xem tất cả →</a>
</div>
<div class="row g-3 mb-5">
    <c:forEach var="d" items="${doctors}">
        <div class="col-md-6 col-lg-3">
            <div class="card h-100 card-hover">
                <div class="card-body d-flex flex-column p-4">
                    <div class="d-flex align-items-center gap-3 mb-3">
                        <div class="doctor-avatar"><i class="bi bi-person-fill"></i></div>
                        <div>
                            <span class="badge bg-primary-subtle mb-1"><c:out value="${d.specialtyName}"/></span>
                            <h6 class="fw-bold mb-0"><c:out value="${d.fullName}"/></h6>
                        </div>
                    </div>
                    <div class="text-muted small mb-2"><c:out value="${d.degree}"/> • ${d.experienceYears} năm KN</div>
                    <div class="small mb-3" style="color: #d97706;">
                        <i class="bi bi-star-fill"></i> <b>${d.avgRating > 0 ? d.avgRating : 'Mới'}</b>
                        <span class="text-muted">(${d.reviewCount} đánh giá)</span>
                    </div>
                    <div class="fw-bold text-primary mb-3">
                        <fmt:formatNumber value="${d.consultationFee}" type="number"/> đ <span class="text-muted fw-normal small">/ lượt</span>
                    </div>
                    <div class="mt-auto d-flex gap-2">
                        <a href="${pageContext.request.contextPath}/doctor-detail?id=${d.id}" class="btn btn-sm btn-outline-secondary w-50">Chi tiết</a>
                        <a href="${pageContext.request.contextPath}/patient/booking?doctorId=${d.id}" class="btn btn-sm btn-primary w-50">Đặt lịch</a>
                    </div>
                </div>
            </div>
        </div>
    </c:forEach>
</div>

<h4 class="section-title mb-3">Bảng giá Dịch vụ kỹ thuật</h4>
<div class="card overflow-hidden">
    <div class="table-responsive">
        <table class="table table-hover mb-0 align-middle">
            <thead>
                <tr>
                    <th>Tên dịch vụ</th>
                    <th>Chuyên khoa</th>
                    <th>Thời gian</th>
                    <th>Mô tả</th>
                    <th class="text-end">Chi phí</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="sv" items="${services}">
                    <tr>
                        <td class="fw-semibold"><c:out value="${sv.name}"/></td>
                        <td><span class="badge bg-primary-subtle"><c:out value="${sv.specialtyName}"/></span></td>
                        <td class="text-muted small">${sv.durationMinutes} phút</td>
                        <td class="text-muted small"><c:out value="${sv.description}"/></td>
                        <td class="text-end fw-bold text-primary"><fmt:formatNumber value="${sv.price}" type="number"/> đ</td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
