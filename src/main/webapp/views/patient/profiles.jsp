<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Hồ sơ người khám · Phòng khám Minh Tâm"/></jsp:include>

<div class="page-header">
    <div>
        <h1 class="page-title">Hồ sơ người đi khám</h1>
        <p class="page-subtitle">Quản lý thông tin của bạn và người thân trong gia đình để chọn nhanh khi đăng ký khám</p>
    </div>
    <a href="${pageContext.request.contextPath}/patient/booking" class="btn btn-primary">Đi tới Đặt lịch khám</a>
</div>

<c:if test="${param.ok == '1'}">
    <div class="alert alert-success py-2 small">Đã cập nhật hồ sơ người khám.</div>
</c:if>
<c:if test="${not empty error}">
    <div class="alert alert-danger py-2 small"><c:out value="${error}"/></div>
</c:if>

<div class="row g-4">
    <div class="col-lg-7">
        <div class="d-flex flex-column gap-3">
            <c:forEach var="p" items="${profiles}">
                <div class="card p-3">
                    <div class="d-flex justify-content-between align-items-start gap-2">
                        <div>
                            <span class="status-badge ${p.relationship == 'SELF' ? 'status-confirmed' : 'status-neutral'} mb-1">
                                ${p.relationshipLabel}
                            </span>
                            <h2 class="h6 fw-bold mb-0 mt-1"><c:out value="${p.fullName}"/></h2>
                        </div>
                        <c:if test="${p.relationship != 'SELF'}">
                            <form action="${pageContext.request.contextPath}/patient/profiles" method="post"
                                  onsubmit="return confirm('Xóa hồ sơ này khỏi danh sách?')">
                                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="id" value="${p.id}">
                                <button type="submit" class="btn btn-sm btn-outline-danger">Xóa</button>
                            </form>
                        </c:if>
                    </div>
                    <div class="row g-2 small text-muted mt-2 pt-2 border-top">
                        <div class="col-sm-6">Điện thoại: <b class="text-dark"><c:out value="${p.phone}"/></b></div>
                        <div class="col-sm-6">
                            Giới tính:
                            <b class="text-dark">
                                <c:choose>
                                    <c:when test="${p.gender == 'MALE'}">Nam</c:when>
                                    <c:when test="${p.gender == 'FEMALE'}">Nữ</c:when>
                                    <c:otherwise>Khác</c:otherwise>
                                </c:choose>
                            </b>
                            · Ngày sinh: <b class="text-dark">${p.dob != null ? p.dob : 'Chưa khai'}</b>
                        </div>
                        <div class="col-sm-6">Số CCCD/Định danh: <b class="text-dark"><c:out value="${not empty p.idCard ? p.idCard : 'Chưa khai'}"/></b></div>
                        <div class="col-12">
                            Tiền sử bệnh / Dị ứng thuốc:
                            <span class="text-dark"><c:out value="${not empty p.medicalHistory ? p.medicalHistory : 'Không ghi nhận'}"/></span>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
    </div>

    <div class="col-lg-5">
        <div class="card">
            <div class="card-header">Thêm hồ sơ người thân</div>
            <div class="card-body p-3">
                <form action="${pageContext.request.contextPath}/patient/profiles" method="post">
                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                    <div class="mb-2">
                        <label class="form-label">Họ và tên người khám *</label>
                        <input type="text" name="fullName" class="form-control" required placeholder="Nhập họ và tên">
                    </div>
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label">Quan hệ với chủ tài khoản</label>
                            <select name="relationship" class="form-select">
                                <option value="PARENT">Bố / Mẹ</option>
                                <option value="CHILD">Con cái</option>
                                <option value="SPOUSE">Vợ / Chồng</option>
                                <option value="OTHER">Người thân khác</option>
                            </select>
                        </div>
                        <div class="col-6">
                            <label class="form-label">Giới tính</label>
                            <select name="gender" class="form-select">
                                <option value="MALE">Nam</option>
                                <option value="FEMALE">Nữ</option>
                                <option value="OTHER">Khác</option>
                            </select>
                        </div>
                    </div>
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label">Ngày sinh</label>
                            <input type="date" name="dob" max="${todayStr}" class="form-control">
                        </div>
                        <div class="col-6">
                            <label class="form-label">Số điện thoại liên hệ *</label>
                            <input type="text" name="phone" class="form-control" required placeholder="09xxxxxxxx">
                        </div>
                    </div>
                    <div class="mb-2">
                        <label class="form-label">Số CCCD / Mã BHYT (nếu có)</label>
                        <input type="text" name="idCard" class="form-control">
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Tiền sử bệnh lý / Dị ứng cần lưu ý cho bác sĩ</label>
                        <textarea name="medicalHistory" rows="2" class="form-control" placeholder="Ví dụ: Tăng huyết áp, dị ứng Penicillin..."></textarea>
                    </div>
                    <button type="submit" class="btn btn-primary w-100">Lưu hồ sơ người khám</button>
                </form>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
