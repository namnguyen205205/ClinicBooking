<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Danh mục Bác sĩ · Quản trị"/></jsp:include>

<div class="page-header">
    <div>
        <h1 class="page-title">Danh mục Bác sĩ chuyên khoa</h1>
        <p class="page-subtitle">Quản lý tài khoản đăng nhập, chuyên khoa phụ trách, phòng khám và mức giá khám</p>
    </div>
</div>

<c:if test="${param.ok == '1'}">
    <div class="alert alert-success py-2 small">Đã cập nhật danh sách bác sĩ.</div>
</c:if>
<c:if test="${not empty error}">
    <div class="alert alert-danger py-2 small"><c:out value="${error}"/></div>
</c:if>

<div class="row g-4">
    <div class="col-lg-8">
        <div class="card">
            <div class="table-responsive">
                <table class="table table-hover">
                    <thead>
                        <tr>
                            <th>Bác sĩ & Liên hệ</th>
                            <th>Chuyên khoa / Học vị</th>
                            <th>Phòng</th>
                            <th class="text-end">Giá khám</th>
                            <th class="text-end">Trạng thái</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="d" items="${doctors}">
                            <tr>
                                <td>
                                    <div class="fw-semibold"><c:out value="${d.fullName}"/></div>
                                    <div class="small text-muted"><c:out value="${d.email}"/> · <c:out value="${d.phone}"/></div>
                                </td>
                                <td>
                                    <div><c:out value="${d.specialtyName}"/></div>
                                    <div class="small text-muted"><c:out value="${d.degree}"/> (${d.experienceYears} năm)</div>
                                </td>
                                <td class="fw-semibold"><c:out value="${d.roomNumber}"/></td>
                                <td class="text-end price-text fw-semibold"><fmt:formatNumber value="${d.consultationFee}" type="number"/> đ</td>
                                <td class="text-end">
                                    <form action="${pageContext.request.contextPath}/admin/doctors" method="post"
                                          onsubmit="return confirm('Ngừng tiếp nhận lịch hẹn cho bác sĩ này?')">
                                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="id" value="${d.id}">
                                        <button type="submit" class="btn btn-sm btn-outline-danger">Ngừng hoạt động</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <div class="col-lg-4">
        <div class="card">
            <div class="card-header">Thêm hồ sơ Bác sĩ mới</div>
            <div class="card-body p-3">
                <form action="${pageContext.request.contextPath}/admin/doctors" method="post">
                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                    <div class="mb-2">
                        <label class="form-label">Họ và tên bác sĩ *</label>
                        <input type="text" name="fullName" class="form-control" placeholder="BS. Nguyễn Văn..." required>
                    </div>
                    <div class="mb-2">
                        <label class="form-label">Email đăng nhập *</label>
                        <input type="email" name="email" class="form-control" placeholder="bs.ten@clinic.vn" required>
                    </div>
                    <div class="mb-2">
                        <label class="form-label">Mật khẩu khởi tạo (từ 8 ký tự) *</label>
                        <input type="password" name="password" class="form-control" minlength="8" placeholder="Ví dụ: Bacsi@123" required>
                    </div>
                    <div class="mb-2">
                        <label class="form-label">Số điện thoại *</label>
                        <input type="text" name="phone" class="form-control" placeholder="09xxxxxxxx" required>
                    </div>
                    <div class="mb-2">
                        <label class="form-label">Chuyên khoa *</label>
                        <select name="specialtyId" class="form-select" required>
                            <c:forEach var="sp" items="${specialties}">
                                <option value="${sp.id}"><c:out value="${sp.name}"/></option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="mb-2">
                        <label class="form-label">Học vị / Chức danh *</label>
                        <input type="text" name="degree" class="form-control" placeholder="BS. CKI / ThS. BS..." required>
                    </div>
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label">Năm KN *</label>
                            <input type="number" name="experienceYears" min="0" max="80" value="5" class="form-control" required>
                        </div>
                        <div class="col-6">
                            <label class="form-label">Phòng khám *</label>
                            <input type="text" name="roomNumber" value="P.301" class="form-control" required>
                        </div>
                    </div>
                    <div class="mb-2">
                        <label class="form-label">Giá khám niêm yết (VNĐ) *</label>
                        <input type="number" name="consultationFee" min="0" step="10000" value="250000" class="form-control" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Tóm tắt kinh nghiệm chuyên môn</label>
                        <textarea name="bio" rows="2" class="form-control"></textarea>
                    </div>
                    <button type="submit" class="btn btn-primary w-100">Tạo tài khoản Bác sĩ</button>
                </form>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
