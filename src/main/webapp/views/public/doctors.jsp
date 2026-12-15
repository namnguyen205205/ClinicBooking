<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Danh sách Bác sĩ - ClinicCare"/></jsp:include>

<h3 class="fw-bold text-primary mb-3"><i class="bi bi-search"></i> Tìm kiếm & Lọc Bác sĩ</h3>

<form action="${pageContext.request.contextPath}/doctors" method="get" class="card shadow-sm p-3 mb-4">
    <div class="row g-2 align-items-end">
        <div class="col-md-4">
            <label class="form-label small fw-semibold">Từ khóa (tên bác sĩ, học vị)</label>
            <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="form-control" placeholder="VD: Nguyễn Văn An...">
        </div>
        <div class="col-md-3">
            <label class="form-label small fw-semibold">Chuyên khoa</label>
            <select name="specialtyId" class="form-select">
                <option value="">-- Tất cả chuyên khoa --</option>
                <c:forEach var="sp" items="${specialties}">
                    <option value="${sp.id}" ${specialtyId == sp.id ? 'selected' : ''}>
                        <c:out value="${sp.name}"/>
                    </option>
                </c:forEach>
            </select>
        </div>
        <div class="col-md-3">
            <label class="form-label small fw-semibold">Phí khám tối đa</label>
            <select name="maxFee" class="form-select">
                <option value="">-- Mọi mức giá --</option>
                <option value="200000" ${maxFee == 200000 ? 'selected' : ''}>Dưới 200.000đ</option>
                <option value="230000" ${maxFee == 230000 ? 'selected' : ''}>Dưới 230.000đ</option>
                <option value="300000" ${maxFee == 300000 ? 'selected' : ''}>Dưới 300.000đ</option>
            </select>
        </div>
        <div class="col-md-2 d-flex gap-1">
            <button type="submit" class="btn btn-primary w-100">Lọc</button>
            <a href="${pageContext.request.contextPath}/doctors" class="btn btn-outline-secondary">Xóa</a>
        </div>
    </div>
</form>

<c:if test="${empty doctors}">
    <div class="alert alert-warning">Không tìm thấy bác sĩ nào phù hợp tiêu chí lọc.</div>
</c:if>

<div class="row g-3">
    <c:forEach var="d" items="${doctors}">
        <div class="col-md-4">
            <div class="card shadow-sm h-100 card-hover">
                <div class="card-body d-flex flex-column">
                    <div class="d-flex justify-content-between align-items-start mb-2">
                        <span class="badge bg-primary-subtle text-primary"><c:out value="${d.specialtyName}"/></span>
                        <span class="text-warning small fw-semibold">
                            <i class="bi bi-star-fill"></i> ${d.avgRating > 0 ? d.avgRating : 'Mới'} (${d.reviewCount})
                        </span>
                    </div>
                    <h5 class="fw-bold mb-1"><c:out value="${d.fullName}"/></h5>
                    <div class="text-muted small mb-2"><c:out value="${d.degree}"/> • ${d.experienceYears} năm kinh nghiệm • Phòng ${d.roomNumber}</div>
                    <p class="small text-secondary flex-grow-1"><c:out value="${d.bio}"/></p>
                    <div class="d-flex justify-content-between align-items-center border-top pt-3 mt-2">
                        <div class="fw-bold text-success"><fmt:formatNumber value="${d.consultationFee}" type="number"/> đ</div>
                        <div class="d-flex gap-2">
                            <a href="${pageContext.request.contextPath}/doctor-detail?id=${d.id}" class="btn btn-sm btn-outline-primary">Chi tiết</a>
                            <a href="${pageContext.request.contextPath}/patient/booking?doctorId=${d.id}" class="btn btn-sm btn-primary">Đặt lịch</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </c:forEach>
</div>

<c:if test="${totalPages > 1}">
    <nav class="mt-4">
        <ul class="pagination justify-content-center">
            <c:forEach begin="1" end="${totalPages}" var="p">
                <li class="page-item ${p == currentPage ? 'active' : ''}">
                    <a class="page-link" href="${pageContext.request.contextPath}/doctors?page=${p}&keyword=${keyword}&specialtyId=${specialtyId}&maxFee=${maxFee}">${p}</a>
                </li>
            </c:forEach>
        </ul>
    </nav>
</c:if>

<jsp:include page="/views/common/footer.jsp"/>
