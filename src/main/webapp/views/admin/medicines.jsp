<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Danh mục Kho thuốc · Quản trị"/></jsp:include>

<div class="page-header">
    <div>
        <h1 class="page-title">Danh mục Thuốc & Tồn kho dược</h1>
        <p class="page-subtitle">Cập nhật đơn giá và số lượng tồn kho phục vụ bác sĩ kê đơn</p>
    </div>
</div>

<c:if test="${param.ok == '1'}">
    <div class="alert alert-success py-2 small">Đã cập nhật dữ liệu kho thuốc.</div>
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
                            <th>Mã</th>
                            <th>Tên thuốc & Hoạt chất</th>
                            <th>ĐVT</th>
                            <th>Đơn giá (đ) / Tồn kho</th>
                            <th class="text-end">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="m" items="${medicines}">
                            <tr>
                                <td><code><c:out value="${m.code}"/></code></td>
                                <td>
                                    <div class="fw-semibold"><c:out value="${m.name}"/></div>
                                    <div class="small text-muted"><c:out value="${m.description}"/></div>
                                </td>
                                <td><c:out value="${m.unit}"/></td>
                                <td>
                                    <form action="${pageContext.request.contextPath}/admin/medicines" method="post" class="d-flex gap-1 align-items-center">
                                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                        <input type="hidden" name="action" value="update">
                                        <input type="hidden" name="id" value="${m.id}">
                                        <input type="number" name="unitPrice" min="0" value="${m.unitPrice}"
                                               class="form-control form-control-sm num" style="width:100px;" title="Đơn giá">
                                        <input type="number" name="stockQuantity" min="0" value="${m.stockQuantity}"
                                               class="form-control form-control-sm num" style="width:80px;" title="Số lượng tồn">
                                        <button type="submit" class="btn btn-sm btn-outline-primary">Cập nhật</button>
                                    </form>
                                </td>
                                <td class="text-end">
                                    <form action="${pageContext.request.contextPath}/admin/medicines" method="post"
                                          onsubmit="return confirm('Ngừng sử dụng mã thuốc này?')">
                                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="id" value="${m.id}">
                                        <button type="submit" class="btn btn-sm btn-outline-danger">Ngừng</button>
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
            <div class="card-header">Nhập danh mục thuốc mới</div>
            <div class="card-body p-3">
                <form action="${pageContext.request.contextPath}/admin/medicines" method="post">
                    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                    <div class="mb-2">
                        <label class="form-label">Mã thuốc *</label>
                        <input type="text" name="code" class="form-control text-uppercase" placeholder="MED007" required>
                    </div>
                    <div class="mb-2">
                        <label class="form-label">Tên thuốc & Hàm lượng *</label>
                        <input type="text" name="name" class="form-control" placeholder="Ví dụ: Amoxicillin 500mg" required>
                    </div>
                    <div class="row g-2 mb-2">
                        <div class="col-6">
                            <label class="form-label">Đơn vị tính *</label>
                            <input type="text" name="unit" value="Viên" class="form-control" required>
                        </div>
                        <div class="col-6">
                            <label class="form-label">Số lượng nhập *</label>
                            <input type="number" name="stockQuantity" min="0" value="100" class="form-control" required>
                        </div>
                    </div>
                    <div class="mb-2">
                        <label class="form-label">Đơn giá bán (VNĐ) *</label>
                        <input type="number" name="unitPrice" min="0" step="500" value="5000" class="form-control" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label">Nhóm tác dụng / Ghi chú</label>
                        <textarea name="description" rows="2" class="form-control"></textarea>
                    </div>
                    <button type="submit" class="btn btn-primary w-100">Lưu vào kho dược</button>
                </form>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
