<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="currentRole" value="${sessionScope.currentUser != null ? sessionScope.currentUser.role : ''}"/>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Danh sách Bác sĩ · Phòng khám Minh Tâm"/></jsp:include>

<div class="page-header">
    <div>
        <h1 class="page-title">Danh sách Bác sĩ chuyên khoa</h1>
        <p class="page-subtitle">Tra cứu thông tin chuyên môn, phòng khám và đăng ký giờ hẹn phù hợp</p>
    </div>
</div>

<form action="${pageContext.request.contextPath}/doctors" method="get" class="card p-3 mb-4">
    <div class="row g-2 align-items-end">
        <div class="col-md-4">
            <label class="form-label">Tìm theo tên hoặc học vị</label>
            <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="form-control" placeholder="Ví dụ: Nguyễn Văn An, Nội khoa...">
        </div>
        <div class="col-md-3">
            <label class="form-label">Chuyên khoa</label>
            <select name="specialtyId" class="form-select">
                <option value="">Tất cả chuyên khoa</option>
                <c:forEach var="sp" items="${specialties}">
                    <option value="${sp.id}" ${specialtyId == sp.id ? 'selected' : ''}>
                        <c:out value="${sp.name}"/>
                    </option>
                </c:forEach>
            </select>
        </div>
        <div class="col-md-3">
            <label class="form-label">Mức phí khám</label>
            <select name="maxFee" class="form-select">
                <option value="">Tất cả mức phí</option>
                <option value="200000" ${maxFee == 200000 ? 'selected' : ''}>Từ 200.000đ trở xuống</option>
                <option value="230000" ${maxFee == 230000 ? 'selected' : ''}>Từ 230.000đ trở xuống</option>
                <option value="300000" ${maxFee == 300000 ? 'selected' : ''}>Từ 300.000đ trở xuống</option>
            </select>
        </div>
        <div class="col-md-2 d-flex gap-2">
            <button type="submit" class="btn btn-primary flex-grow-1">Tìm kiếm</button>
            <a href="${pageContext.request.contextPath}/doctors" class="btn btn-outline-secondary">Đặt lại</a>
        </div>
    </div>
</form>

<c:if test="${empty doctors}">
    <div class="card p-4 text-center text-muted">
        Không tìm thấy bác sĩ phù hợp với điều kiện lọc. Bạn vui lòng chọn chuyên khoa hoặc mức phí khác.
    </div>
</c:if>

<div class="row g-3">
    <c:forEach var="d" items="${doctors}">
        <div class="col-md-6">
            <div class="card h-100">
                <div class="card-body p-3 d-flex flex-column">
                    <div class="d-flex gap-3">
                        <div class="doctor-initials">BS</div>
                        <div class="flex-grow-1">
                            <div class="d-flex justify-content-between align-items-start gap-2">
                                <div>
                                    <h2 class="h6 fw-bold mb-0"><c:out value="${d.fullName}"/></h2>
                                    <div class="small text-muted"><c:out value="${d.degree}"/> · ${d.experienceYears} năm kinh nghiệm</div>
                                </div>
                                <span class="status-badge status-confirmed"><c:out value="${d.specialtyName}"/></span>
                            </div>
                            <p class="small text-muted mt-2 mb-2"><c:out value="${d.bio}"/></p>
                            <div class="small text-muted">
                                Phòng làm việc: <b class="text-dark"><c:out value="${d.roomNumber}"/></b>
                                <c:if test="${d.reviewCount > 0}">
                                    · Đánh giá: <b class="text-dark">${d.avgRating}/5</b> (${d.reviewCount} lượt)
                                </c:if>
                            </div>
                        </div>
                    </div>

                    <div class="d-flex justify-content-between align-items-center border-top pt-2 mt-3">
                        <div class="small">
                            Phí khám: <b class="price-text" style="color:#143247;"><fmt:formatNumber value="${d.consultationFee}" type="number"/> đ</b>
                        </div>
                        <div class="d-flex gap-2">
                            <a href="${pageContext.request.contextPath}/doctor-detail?id=${d.id}" class="btn btn-sm btn-outline-secondary">Chi tiết</a>
                            <c:if test="${currentRole != 'ADMIN' && currentRole != 'DOCTOR'}">
                                <a href="${pageContext.request.contextPath}/patient/booking?doctorId=${d.id}" class="btn btn-sm btn-primary">Đặt lịch khám</a>
                            </c:if>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </c:forEach>
</div>

<c:if test="${totalPages > 1}">
    <nav class="mt-4" aria-label="Phân trang danh sách bác sĩ">
        <ul class="pagination pagination-sm justify-content-center mb-0">
            <c:forEach begin="1" end="${totalPages}" var="p">
                <li class="page-item ${p == currentPage ? 'active' : ''}">
                    <c:url var="pageUrl" value="/doctors">
                        <c:param name="page" value="${p}"/>
                        <c:param name="keyword" value="${keyword}"/>
                        <c:param name="specialtyId" value="${specialtyId}"/>
                        <c:param name="maxFee" value="${maxFee}"/>
                    </c:url>
                    <a class="page-link" href="<c:out value='${pageUrl}'/>">${p}</a>
                </li>
            </c:forEach>
        </ul>
    </nav>
</c:if>

<jsp:include page="/views/common/footer.jsp"/>
