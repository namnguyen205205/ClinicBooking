<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="currentRole" value="${sessionScope.currentUser != null ? sessionScope.currentUser.role : ''}"/>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Phòng khám Đa khoa Minh Tâm"/></jsp:include>

<div class="home-intro-panel p-4 mb-4">
    <div class="row g-4 align-items-center">
        <div class="col-lg-7">
            <h1 class="h4 fw-bold mb-2" style="color:#143247;">Đăng ký lịch khám chuyên khoa theo khung giờ</h1>
            <p class="text-muted mb-3">
                Bệnh nhân có thể xem trước lịch trống của từng bác sĩ, đăng ký khám cho bản thân hoặc người nhà để giảm thời gian chờ tại quầy tiếp đón.
            </p>

            <form action="${pageContext.request.contextPath}/doctors" method="get" class="row g-2 mb-3">
                <div class="col-sm-6">
                    <input type="text" name="keyword" class="form-control" placeholder="Nhập tên bác sĩ hoặc triệu chứng, chuyên khoa...">
                </div>
                <div class="col-sm-4">
                    <select name="specialtyId" class="form-select">
                        <option value="">Tất cả chuyên khoa</option>
                        <c:forEach var="sp" items="${specialties}">
                            <option value="${sp.id}"><c:out value="${sp.name}"/></option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-sm-2">
                    <button type="submit" class="btn btn-primary w-100">Tìm</button>
                </div>
            </form>

            <div class="d-flex flex-wrap gap-2">
                <c:choose>
                    <c:when test="${currentRole == 'ADMIN'}">
                        <a href="${pageContext.request.contextPath}/admin/checkin" class="btn btn-primary">Mở Quầy tiếp đón</a>
                        <a href="${pageContext.request.contextPath}/admin/dashboard" class="btn btn-outline-secondary">Về trang Quản trị</a>
                    </c:when>
                    <c:when test="${currentRole == 'DOCTOR'}">
                        <a href="${pageContext.request.contextPath}/doctor/schedule" class="btn btn-primary">Mở Danh sách khám hôm nay</a>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/patient/booking" class="btn btn-primary">
                            <i class="bi bi-calendar2-plus me-1"></i> Đặt lịch khám
                        </a>
                        <a href="${pageContext.request.contextPath}/doctors" class="btn btn-outline-primary">
                            Xem danh sách bác sĩ
                        </a>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <div class="col-lg-5">
            <div class="p-3 rounded border bg-light">
                <div class="fw-semibold mb-2" style="color:#143247;">Hướng dẫn quy trình đi khám</div>
                <div class="small mb-2">
                    <span class="step-num">1</span>
                    <b>Chọn bác sĩ & giờ hẹn:</b> Đặt trực tuyến trước cho bản thân hoặc người nhà.
                </div>
                <div class="small mb-2">
                    <span class="step-num">2</span>
                    <b>Tiếp đón tại quầy:</b> Đọc số điện thoại hoặc đưa mã phiếu hẹn để nhận số thứ tự vào phòng.
                </div>
                <div class="small">
                    <span class="step-num">3</span>
                    <b>Khám & nhận đơn thuốc:</b> Xem lại kết quả chẩn đoán, toa thuốc PDF ngay trên tài khoản.
                </div>
            </div>
        </div>
    </div>
</div>

<div class="mb-4">
    <div class="d-flex justify-content-between align-items-center mb-2">
        <h2 class="section-heading mb-0">Các chuyên khoa đang tiếp nhận khám</h2>
    </div>
    <div class="row g-3">
        <c:forEach var="sp" items="${specialties}">
            <div class="col-md-6 col-lg-3">
                <div class="card h-100">
                    <div class="card-body d-flex flex-column p-3">
                        <div class="d-flex justify-content-between align-items-start mb-1">
                            <h3 class="h6 fw-bold mb-0"><c:out value="${sp.name}"/></h3>
                            <span class="status-badge status-neutral">${sp.doctorCount} BS</span>
                        </div>
                        <p class="text-muted small flex-grow-1 mt-1 mb-3"><c:out value="${sp.description}"/></p>
                        <a href="${pageContext.request.contextPath}/doctors?specialtyId=${sp.id}" class="small fw-semibold text-decoration-none">
                            Xem bác sĩ chuyên khoa &rarr;
                        </a>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
</div>

<div class="mb-4">
    <div class="d-flex justify-content-between align-items-center mb-2">
        <h2 class="section-heading mb-0">Bác sĩ phụ trách chuyên môn</h2>
        <a href="${pageContext.request.contextPath}/doctors" class="small fw-semibold text-decoration-none">Xem toàn bộ danh sách &rarr;</a>
    </div>
    <div class="row g-3">
        <c:forEach var="d" items="${doctors}">
            <div class="col-md-6">
                <div class="card h-100">
                    <div class="card-body p-3">
                        <div class="d-flex gap-3">
                            <div class="doctor-initials">BS</div>
                            <div class="flex-grow-1">
                                <div class="d-flex flex-wrap justify-content-between align-items-start gap-1">
                                    <div>
                                        <h3 class="h6 fw-bold mb-0"><c:out value="${d.fullName}"/></h3>
                                        <div class="small text-muted"><c:out value="${d.degree}"/> · <c:out value="${d.specialtyName}"/></div>
                                    </div>
                                    <span class="small text-muted">Phòng <b class="text-dark"><c:out value="${d.roomNumber}"/></b></span>
                                </div>
                                <div class="small text-muted mt-2">
                                    Kinh nghiệm: ${d.experienceYears} năm
                                    <c:if test="${d.reviewCount > 0}">
                                        · Phản hồi bệnh nhân: <b class="text-dark">${d.avgRating}/5</b> (${d.reviewCount} lượt)
                                    </c:if>
                                </div>
                                <div class="d-flex flex-wrap justify-content-between align-items-center mt-3 pt-2 border-top gap-2">
                                    <div class="small">
                                        Giá khám: <b class="price-text" style="color:#143247;"><fmt:formatNumber value="${d.consultationFee}" type="number"/> đ</b>
                                    </div>
                                    <div class="d-flex gap-2">
                                        <a href="${pageContext.request.contextPath}/doctor-detail?id=${d.id}" class="btn btn-sm btn-outline-secondary">Thông tin</a>
                                        <c:if test="${currentRole != 'ADMIN' && currentRole != 'DOCTOR'}">
                                            <a href="${pageContext.request.contextPath}/patient/booking?doctorId=${d.id}" class="btn btn-sm btn-primary">Đặt lịch</a>
                                        </c:if>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
</div>

<div>
    <h2 class="section-heading">Bảng giá dịch vụ cận lâm sàng & thủ thuật niêm yết</h2>
    <div class="card">
        <div class="table-responsive">
            <table class="table table-hover">
                <thead>
                    <tr>
                        <th>Tên dịch vụ</th>
                        <th>Chuyên khoa</th>
                        <th>Thời gian thực hiện</th>
                        <th>Ghi chú</th>
                        <th class="text-end">Đơn giá niêm yết</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="sv" items="${services}">
                        <tr>
                            <td class="fw-semibold"><c:out value="${sv.name}"/></td>
                            <td class="small"><c:out value="${sv.specialtyName}"/></td>
                            <td class="small text-muted">Khoảng ${sv.durationMinutes} phút</td>
                            <td class="small text-muted"><c:out value="${sv.description}"/></td>
                            <td class="text-end fw-semibold price-text"><fmt:formatNumber value="${sv.price}" type="number"/> đ</td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
