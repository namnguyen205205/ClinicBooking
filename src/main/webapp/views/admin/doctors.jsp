<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Quản lý Bác sĩ - Admin"/></jsp:include>

<h3 class="fw-bold text-primary mb-3"><i class="bi bi-person-badge"></i> Quản lý Bác sĩ</h3>
<c:if test="${param.ok == '1'}"><div class="alert alert-success">Cập nhật danh sách bác sĩ thành công!</div></c:if>

<div class="row g-4">
    <div class="col-lg-8">
        <div class="card shadow-sm">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>Họ tên & Email</th>
                            <th>Chuyên khoa</th>
                            <th>Phòng / Phí</th>
                            <th class="text-end">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="d" items="${doctors}">
                            <tr>
                                <td><b><c:out value="${d.fullName}"/></b><br><small class="text-muted">${d.email}</small></td>
                                <td><span class="badge bg-info-subtle text-info"><c:out value="${d.specialtyName}"/></span><br><small>${d.degree}</small></td>
                                <td>${d.roomNumber}<br><b class="text-success"><fmt:formatNumber value="${d.consultationFee}" type="number"/> đ</b></td>
                                <td class="text-end">
                                    <form action="${pageContext.request.contextPath}/admin/doctors" method="post" onsubmit="return confirm('Khóa tài khoản bác sĩ này?')">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="id" value="${d.id}">
                                        <button type="submit" class="btn btn-sm btn-outline-danger">Khóa</button>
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
        <div class="card shadow-sm p-4">
            <h5 class="fw-bold text-primary mb-3">Thêm Bác sĩ mới</h5>
            <form action="${pageContext.request.contextPath}/admin/doctors" method="post">
                <div class="mb-2"><label class="form-label small">Họ tên</label><input type="text" name="fullName" class="form-control" required></div>
                <div class="mb-2"><label class="form-label small">Email đăng nhập</label><input type="email" name="email" class="form-control" required></div>
                <div class="mb-2"><label class="form-label small">Mật khẩu mặc định</label><input type="password" name="password" value="123456" class="form-control" required></div>
                <div class="mb-2"><label class="form-label small">SĐT</label><input type="text" name="phone" class="form-control" required></div>
                <div class="mb-2">
                    <label class="form-label small">Chuyên khoa</label>
                    <select name="specialtyId" class="form-select" required>
                        <c:forEach var="sp" items="${specialties}">
                            <option value="${sp.id}"><c:out value="${sp.name}"/></option>
                        </c:forEach>
                    </select>
                </div>
                <div class="mb-2"><label class="form-label small">Học vị</label><input type="text" name="degree" class="form-control" placeholder="ThS. BS..." required></div>
                <div class="row g-2 mb-2">
                    <div class="col-6"><label class="form-label small">Kinh nghiệm (năm)</label><input type="number" name="experienceYears" value="5" class="form-control" required></div>
                    <div class="col-6"><label class="form-label small">Số phòng</label><input type="text" name="roomNumber" value="P.301" class="form-control" required></div>
                </div>
                <div class="mb-2"><label class="form-label small">Phí khám (VNĐ)</label><input type="number" name="consultationFee" value="250000" class="form-control" required></div>
                <div class="mb-3"><label class="form-label small">Giới thiệu</label><textarea name="bio" rows="2" class="form-control"></textarea></div>
                <button type="submit" class="btn btn-primary w-100">Tạo hồ sơ Bác sĩ</button>
            </form>
        </div>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
