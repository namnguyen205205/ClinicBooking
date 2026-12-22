<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Sổ lịch hẹn · Quản trị phòng khám"/></jsp:include>

<div class="page-header">
    <div>
        <h1 class="page-title">Sổ quản lý lịch hẹn toàn phòng khám</h1>
        <p class="page-subtitle">Tra cứu phiếu hẹn theo mã, họ tên, số điện thoại hoặc lọc theo ngày khám</p>
    </div>
</div>

<c:if test="${param.updated == '1'}">
    <div class="alert alert-success py-2 small">Đã cập nhật trạng thái phiếu hẹn.</div>
</c:if>

<form action="${pageContext.request.contextPath}/admin/appointments" method="get" class="card p-3 mb-3">
    <div class="row g-2 align-items-end">
        <div class="col-md-4">
            <label class="form-label">Từ khóa tìm kiếm</label>
            <input type="text" name="keyword" value="<c:out value='${keyword}'/>" class="form-control"
                   placeholder="Mã phiếu, tên bệnh nhân, SĐT, bác sĩ...">
        </div>
        <div class="col-md-3">
            <label class="form-label">Ngày khám</label>
            <input type="date" name="date" value="${selectedDate}" class="form-control">
        </div>
        <div class="col-md-3">
            <label class="form-label">Trạng thái</label>
            <select name="status" class="form-select">
                <option value="">Tất cả trạng thái</option>
                <option value="CONFIRMED" ${selectedStatus == 'CONFIRMED' ? 'selected' : ''}>Đã đặt hẹn</option>
                <option value="CHECKED_IN" ${selectedStatus == 'CHECKED_IN' ? 'selected' : ''}>Chờ vào khám</option>
                <option value="COMPLETED" ${selectedStatus == 'COMPLETED' ? 'selected' : ''}>Đã khám xong</option>
                <option value="CANCELLED" ${selectedStatus == 'CANCELLED' ? 'selected' : ''}>Đã hủy</option>
            </select>
        </div>
        <div class="col-md-2 d-flex gap-2">
            <button type="submit" class="btn btn-primary flex-grow-1">Lọc</button>
            <a href="${pageContext.request.contextPath}/admin/appointments" class="btn btn-outline-secondary">Xóa</a>
        </div>
    </div>
</form>

<div class="card">
    <div class="table-responsive">
        <table class="table table-hover">
            <thead>
                <tr>
                    <th>Mã phiếu</th>
                    <th>Người khám & Liên hệ</th>
                    <th>Bác sĩ / Chuyên khoa</th>
                    <th>Ngày & Giờ</th>
                    <th>Trạng thái</th>
                    <th class="text-end">Thao tác</th>
                </tr>
            </thead>
            <tbody>
                <c:if test="${empty appointments}">
                    <tr><td colspan="6" class="text-center py-4 text-muted">Không có phiếu hẹn nào khớp điều kiện tra cứu.</td></tr>
                </c:if>
                <c:forEach var="a" items="${appointments}">
                    <tr>
                        <td class="num">
                            <b><c:out value="${a.bookingCode}"/></b>
                            <c:if test="${a.queueNumber != null}">
                                <div class="small text-primary fw-semibold">STT #${a.queueNumber}</div>
                            </c:if>
                        </td>
                        <td>
                            <div class="fw-semibold"><c:out value="${a.patientName}"/></div>
                            <div class="small text-muted"><c:out value="${a.patientPhone}"/></div>
                        </td>
                        <td>
                            <div class="fw-semibold"><c:out value="${a.doctorName}"/></div>
                            <div class="small text-muted"><c:out value="${a.specialtyName}"/> · <c:out value="${a.roomNumber}"/></div>
                        </td>
                        <td class="num">
                            <div>${a.appointmentDate}</div>
                            <div class="small text-primary fw-semibold"><c:out value="${a.slotLabel}"/></div>
                        </td>
                        <td><span class="${a.statusBadgeClass}">${a.statusLabel}</span></td>
                        <td class="text-end">
                            <div class="d-flex justify-content-end gap-1 flex-wrap">
                                <c:if test="${(a.status == 'PENDING' || a.status == 'CONFIRMED') && a.appointmentDate.toString() == todayStr}">
                                    <form action="${pageContext.request.contextPath}/admin/checkin" method="post" class="d-inline">
                                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                        <input type="hidden" name="bookingCode" value="${a.bookingCode}">
                                        <button type="submit" class="btn btn-sm btn-primary">Cấp STT</button>
                                    </form>
                                </c:if>
                                <c:if test="${a.status == 'PENDING'}">
                                    <form action="${pageContext.request.contextPath}/admin/appointments" method="post" class="d-inline">
                                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                        <input type="hidden" name="id" value="${a.id}">
                                        <input type="hidden" name="status" value="CONFIRMED">
                                        <button type="submit" class="btn btn-sm btn-outline-primary">Xác nhận</button>
                                    </form>
                                </c:if>
                                <c:if test="${a.status == 'PENDING' || a.status == 'CONFIRMED'}">
                                    <form action="${pageContext.request.contextPath}/admin/appointments" method="post" class="d-inline"
                                          onsubmit="return confirm('Xác nhận hủy phiếu hẹn ${a.bookingCode}?')">
                                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                        <input type="hidden" name="id" value="${a.id}">
                                        <input type="hidden" name="status" value="CANCELLED">
                                        <button type="submit" class="btn btn-sm btn-outline-danger">Hủy</button>
                                    </form>
                                </c:if>
                                <c:if test="${a.hasRecord}">
                                    <a href="${pageContext.request.contextPath}/prescription-pdf?appointmentId=${a.id}" target="_blank" class="btn btn-sm btn-outline-secondary">
                                        Đơn PDF
                                    </a>
                                </c:if>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
