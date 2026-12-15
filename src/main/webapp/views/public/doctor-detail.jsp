<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Chi tiết Bác sĩ"/></jsp:include>

<div class="card shadow-sm p-4 mb-4">
    <div class="row align-items-center">
        <div class="col-md-8">
            <span class="badge bg-primary mb-2"><c:out value="${doctor.specialtyName}"/></span>
            <h2 class="fw-bold mb-1"><c:out value="${doctor.fullName}"/></h2>
            <p class="text-muted mb-2"><c:out value="${doctor.degree}"/> • ${doctor.experienceYears} năm kinh nghiệm • Phòng khám: <b>${doctor.roomNumber}</b></p>
            <p><c:out value="${doctor.bio}"/></p>
            <div class="text-warning fw-semibold">
                <i class="bi bi-star-fill"></i> Đánh giá: ${doctor.avgRating > 0 ? doctor.avgRating : 'Chưa có'} / 5 (${doctor.reviewCount} lượt)
            </div>
        </div>
        <div class="col-md-4 text-md-end mt-3 mt-md-0">
            <div class="text-muted small">Phí khám chuyên khoa</div>
            <div class="fs-3 fw-bold text-success mb-3"><fmt:formatNumber value="${doctor.consultationFee}" type="number"/> đ</div>
            <a href="${pageContext.request.contextPath}/patient/booking?doctorId=${doctor.id}" class="btn btn-primary btn-lg w-100">
                <i class="bi bi-calendar-plus"></i> Đặt lịch với Bác sĩ này
            </a>
        </div>
    </div>
</div>

<h5 class="fw-bold mb-3">Đánh giá từ Bệnh nhân (${doctor.reviewCount})</h5>
<c:if test="${empty reviews}">
    <div class="alert alert-light border">Chưa có đánh giá nào cho bác sĩ này.</div>
</c:if>
<c:forEach var="r" items="${reviews}">
    <div class="card shadow-sm mb-2">
        <div class="card-body">
            <div class="d-flex justify-content-between">
                <b><c:out value="${r.patientName}"/></b>
                <span class="text-warning">
                    <c:forEach begin="1" end="${r.rating}">★</c:forEach>
                </span>
            </div>
            <p class="mb-1 mt-1"><c:out value="${r.comment}"/></p>
            <small class="text-muted">${r.createdAt}</small>
        </div>
    </div>
</c:forEach>

<jsp:include page="/views/common/footer.jsp"/>
