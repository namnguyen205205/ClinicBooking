<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="currentRole" value="${sessionScope.currentUser != null ? sessionScope.currentUser.role : ''}"/>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="${doctor.fullName} · Thông tin Bác sĩ"/></jsp:include>

<div class="mb-3">
    <a href="${pageContext.request.contextPath}/doctors" class="small text-decoration-none">&larr; Quay lại danh sách bác sĩ</a>
</div>

<div class="card p-4 mb-4">
    <div class="row g-4 align-items-center">
        <div class="col-md-8">
            <div class="d-flex align-items-center gap-3 mb-2">
                <div class="doctor-initials" style="width:56px;height:56px;font-size:1.1rem;">BS</div>
                <div>
                    <span class="status-badge status-confirmed mb-1"><c:out value="${doctor.specialtyName}"/></span>
                    <h1 class="h4 fw-bold mb-0" style="color:#143247;"><c:out value="${doctor.fullName}"/></h1>
                </div>
            </div>
            <div class="small text-muted mb-2">
                Học vị: <b class="text-dark"><c:out value="${doctor.degree}"/></b>
                · Kinh nghiệm công tác: <b class="text-dark">${doctor.experienceYears} năm</b>
                · Phòng khám: <b class="text-dark"><c:out value="${doctor.roomNumber}"/></b>
            </div>
            <p class="mb-2"><c:out value="${doctor.bio}"/></p>
            <div class="small text-muted">
                Phản hồi sau khám:
                <c:choose>
                    <c:when test="${doctor.reviewCount > 0}">
                        <b class="text-dark">${doctor.avgRating}/5</b> (${doctor.reviewCount} bệnh nhân đã đánh giá)
                    </c:when>
                    <c:otherwise>Chưa có nhận xét</c:otherwise>
                </c:choose>
            </div>
        </div>
        <div class="col-md-4">
            <div class="p-3 rounded border bg-light">
                <div class="small text-muted">Phí khám chuyên khoa niêm yết</div>
                <div class="fs-4 fw-bold price-text my-1" style="color:#143247;">
                    <fmt:formatNumber value="${doctor.consultationFee}" type="number"/> đ
                </div>
                <div class="small text-muted mb-3">Chưa bao gồm dịch vụ cận lâm sàng và thuốc (nếu có)</div>
                <c:if test="${currentRole != 'ADMIN' && currentRole != 'DOCTOR'}">
                    <a href="${pageContext.request.contextPath}/patient/booking?doctorId=${doctor.id}" class="btn btn-primary w-100">
                        Chọn khung giờ đặt khám
                    </a>
                </c:if>
            </div>
        </div>
    </div>
</div>

<h2 class="section-heading">Nhận xét từ bệnh nhân đã khám (${doctor.reviewCount})</h2>
<c:if test="${empty reviews}">
    <div class="card p-3 text-muted small">Chưa có nhận xét nào cho bác sĩ này.</div>
</c:if>
<div class="d-flex flex-column gap-2">
    <c:forEach var="r" items="${reviews}">
        <div class="card p-3">
            <div class="d-flex justify-content-between align-items-center mb-1">
                <span class="fw-semibold small"><c:out value="${r.patientName}"/></span>
                <span class="small" style="color:#b45309;">
                    <c:forEach begin="1" end="${r.rating}">&#9733;</c:forEach> (${r.rating}/5)
                </span>
            </div>
            <div class="small"><c:out value="${r.comment}"/></div>
            <div class="text-muted mt-1" style="font-size:0.77rem;">${r.createdAt}</div>
        </div>
    </c:forEach>
</div>

<jsp:include page="/views/common/footer.jsp"/>
