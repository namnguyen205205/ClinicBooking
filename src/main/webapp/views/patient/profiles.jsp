<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Hồ sơ người thân - ClinicCare"/></jsp:include>

<div class="d-flex justify-content-between align-items-center mb-3">
    <h3 class="fw-bold text-primary mb-0"><i class="bi bi-people"></i> Hồ sơ người khám (Bản thân & Người thân)</h3>
    <a href="${pageContext.request.contextPath}/patient/booking" class="btn btn-primary">Đặt lịch khám →</a>
</div>

<c:if test="${param.ok == '1'}">
    <div class="alert alert-success">Cập nhật danh sách hồ sơ thành công!</div>
</c:if>

<div class="row g-4">
    <div class="col-lg-7">
        <div class="row g-3">
            <c:forEach var="p" items="${profiles}">
                <div class="col-md-6">
                    <div class="card shadow-sm h-100">
                        <div class="card-body">
                            <div class="d-flex justify-content-between align-items-start">
                                <span class="badge bg-primary-subtle text-primary">${p.relationshipLabel}</span>
                                <c:if test="${p.relationship != 'SELF'}">
                                    <form action="${pageContext.request.contextPath}/patient/profiles" method="post" onsubmit="return confirm('Xóa hồ sơ này?')">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="id" value="${p.id}">
                                        <button type="submit" class="btn btn-sm btn-outline-danger py-0">Xóa</button>
                                    </form>
                                </c:if>
                            </div>
                            <h5 class="fw-bold mt-2 mb-1"><c:out value="${p.fullName}"/></h5>
                            <div class="small text-muted">SĐT: <c:out value="${p.phone}"/></div>
                            <div class="small text-muted">Ngày sinh: ${p.dob != null ? p.dob : '-'} • Giới tính: ${p.gender}</div>
                            <div class="small text-muted">CCCD: <c:out value="${p.idCard != null ? p.idCard : '-'}"/></div>
                            <div class="small mt-2"><b>Tiền sử bệnh:</b> <c:out value="${p.medicalHistory != null ? p.medicalHistory : 'Không có'}"/></div>
                        </div>
                    </div>
                </div>
            </c:forEach>
        </div>
    </div>

    <div class="col-lg-5">
        <div class="card shadow-sm">
            <div class="card-body p-4">
                <h5 class="fw-bold text-primary mb-3"><i class="bi bi-person-plus"></i> Thêm hồ sơ người thân</h5>
                <form action="${pageContext.request.contextPath}/patient/profiles" method="post">
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Họ và tên người khám</label>
                        <input type="text" name="fullName" class="form-control" required>
                    </div>
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Mối quan hệ</label>
                            <select name="relationship" class="form-select">
                                <option value="PARENT">Bố / Mẹ</option>
                                <option value="CHILD">Con cái</option>
                                <option value="SPOUSE">Vợ / Chồng</option>
                                <option value="OTHER">Khác</option>
                            </select>
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Giới tính</label>
                            <select name="gender" class="form-select">
                                <option value="MALE">Nam</option>
                                <option value="FEMALE">Nữ</option>
                                <option value="OTHER">Khác</option>
                            </select>
                        </div>
                    </div>
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Ngày sinh</label>
                            <input type="date" name="dob" class="form-control">
                        </div>
                        <div class="col-6">
                            <label class="form-label small fw-semibold">Số điện thoại</label>
                            <input type="text" name="phone" class="form-control" required>
                        </div>
                    </div>
                    <div class="mb-2">
                        <label class="form-label small fw-semibold">Số CCCD</label>
                        <input type="text" name="idCard" class="form-control">
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Tiền sử bệnh / Dị ứng</label>
                        <textarea name="medicalHistory" rows="2" class="form-control" placeholder="VD: Huyết áp cao, dị ứng kháng sinh..."></textarea>
                    </div>
                    <button type="submit" class="btn btn-primary w-100">Lưu hồ sơ</button>
                </form>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
