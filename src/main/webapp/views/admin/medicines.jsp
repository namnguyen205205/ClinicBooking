<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Quản lý Kho thuốc - Admin"/></jsp:include>

<h3 class="fw-bold text-primary mb-3"><i class="bi bi-capsule"></i> Quản lý Kho thuốc</h3>
<c:if test="${param.ok == '1'}"><div class="alert alert-success">Đã cập nhật kho thuốc!</div></c:if>

<div class="row g-4">
    <div class="col-lg-8">
        <div class="card shadow-sm">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr><th>Mã</th><th>Tên thuốc</th><th>ĐVT</th><th>Đơn giá / Tồn kho</th><th class="text-end">Xóa</th></tr>
                    </thead>
                    <tbody>
                        <c:forEach var="m" items="${medicines}">
                            <tr>
                                <td><code>${m.code}</code></td>
                                <td><b><c:out value="${m.name}"/></b><br><small class="text-muted"><c:out value="${m.description}"/></small></td>
                                <td>${m.unit}</td>
                                <td>
                                    <form action="${pageContext.request.contextPath}/admin/medicines" method="post" class="d-flex gap-1 align-items-center">
                                        <input type="hidden" name="action" value="update">
                                        <input type="hidden" name="id" value="${m.id}">
                                        <input type="number" name="unitPrice" value="${m.unitPrice}" class="form-control form-control-sm" style="width:95px;">
                                        <input type="number" name="stockQuantity" value="${m.stockQuantity}" class="form-control form-control-sm" style="width:75px;">
                                        <button type="submit" class="btn btn-sm btn-outline-primary">Lưu</button>
                                    </form>
                                </td>
                                <td class="text-end">
                                    <form action="${pageContext.request.contextPath}/admin/medicines" method="post" onsubmit="return confirm('Xóa thuốc này?')">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="id" value="${m.id}">
                                        <button type="submit" class="btn btn-sm btn-outline-danger">Xóa</button>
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
            <h5 class="fw-bold text-primary mb-3">Nhập thuốc mới</h5>
            <form action="${pageContext.request.contextPath}/admin/medicines" method="post">
                <div class="mb-2"><label class="form-label small">Mã thuốc</label><input type="text" name="code" class="form-control" placeholder="MED007" required></div>
                <div class="mb-2"><label class="form-label small">Tên thuốc</label><input type="text" name="name" class="form-control" required></div>
                <div class="row g-2 mb-2">
                    <div class="col-6"><label class="form-label small">Đơn vị tính</label><input type="text" name="unit" value="Viên" class="form-control" required></div>
                    <div class="col-6"><label class="form-label small">Tồn kho</label><input type="number" name="stockQuantity" value="100" class="form-control" required></div>
                </div>
                <div class="mb-2"><label class="form-label small">Đơn giá (VNĐ)</label><input type="number" name="unitPrice" value="5000" class="form-control" required></div>
                <div class="mb-3"><label class="form-label small">Công dụng</label><textarea name="description" rows="2" class="form-control"></textarea></div>
                <button type="submit" class="btn btn-primary w-100">Thêm vào kho</button>
            </form>
        </div>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
