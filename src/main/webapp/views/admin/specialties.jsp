<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Danh mục Chuyên khoa · Quản trị"/></jsp:include>

<div class="page-header">
    <div>
        <h1 class="page-title">Danh mục Chuyên khoa</h1>
        <p class="page-subtitle">Quản lý các chuyên khoa đang tổ chức tiếp nhận khám tại phòng khám</p>
    </div>
</div>

<c:if test="${param.ok == '1'}">
    <div class="alert alert-success py-2 small">Đã cập nhật danh mục chuyên khoa.</div>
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
                            <th>Tên chuyên khoa</th>
                            <th>Mô tả phạm vi khám</th>
                            <th class="text-center">Số BS</th>
                            <th class="text-end">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="sp" items="${specialties}">
                            <tr>
                                <td class="fw-semibold"><c:out value="${sp.name}"/></td>
                                <td class="small text-muted"><c:out value="${sp.description}"/></td>
                                <td class="text-center num">${sp.doctorCount}</td>
                                <td class="text-end">
                                    <form action="${pageContext.request.contextPath}/admin/specialties" method="post"
                                          onsubmit="return confirm('Ngừng hiển thị chuyên khoa này?')">
                                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="id" value="${sp.id}">
                                        <button type="submit" class="btn btn-sm btn-outline-danger">Ẩn</button>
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
            <div class="card-header">Thêm chuyên khoa mới</div>
            <div class="card-body p-3">
                <form action="${pageContext.request.contextPath}/admin/specialties" method="post">
                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                    <div class="mb-2">
                        <label class="form-label">Tên chuyên khoa *</label>
                        <input type="text" name="name" class="form-control" placeholder="Ví dụ: Nhi khoa, Tim mạch..." required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Mô tả phạm vi chuyên môn</label>
                        <textarea name="description" rows="3" class="form-control"></textarea>
                    </div>
                    <button type="submit" class="btn btn-primary w-100">Lưu chuyên khoa</button>
                </form>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
