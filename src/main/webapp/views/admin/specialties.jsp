<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Quản lý Chuyên khoa - Admin"/></jsp:include>

<h3 class="fw-bold text-primary mb-3"><i class="bi bi-grid"></i> Quản lý Chuyên khoa</h3>
<c:if test="${param.ok == '1'}"><div class="alert alert-success">Đã cập nhật danh mục chuyên khoa!</div></c:if>

<div class="row g-4">
    <div class="col-lg-8">
        <div class="card shadow-sm">
            <table class="table table-hover align-middle mb-0">
                <thead class="table-light">
                    <tr><th>Tên chuyên khoa</th><th>Mô tả</th><th>Số BS</th><th class="text-end">Thao tác</th></tr>
                </thead>
                <tbody>
                    <c:forEach var="sp" items="${specialties}">
                        <tr>
                            <td class="fw-bold"><c:out value="${sp.name}"/></td>
                            <td class="small text-muted"><c:out value="${sp.description}"/></td>
                            <td><span class="badge bg-primary">${sp.doctorCount}</span></td>
                            <td class="text-end">
                                <form action="${pageContext.request.contextPath}/admin/specialties" method="post" onsubmit="return confirm('Ẩn chuyên khoa này?')">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="id" value="${sp.id}">
                                    <button type="submit" class="btn btn-sm btn-outline-danger">Xóa</button>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
    <div class="col-lg-4">
        <div class="card shadow-sm p-4">
            <h5 class="fw-bold text-primary mb-3">Thêm Chuyên khoa</h5>
            <form action="${pageContext.request.contextPath}/admin/specialties" method="post">
                <div class="mb-2"><label class="form-label small">Tên chuyên khoa</label><input type="text" name="name" class="form-control" required></div>
                <div class="mb-3"><label class="form-label small">Mô tả</label><textarea name="description" rows="3" class="form-control"></textarea></div>
                <button type="submit" class="btn btn-primary w-100">Thêm mới</button>
            </form>
        </div>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
