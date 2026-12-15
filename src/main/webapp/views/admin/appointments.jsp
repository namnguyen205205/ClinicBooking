<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Quản lý Lịch hẹn - Admin"/></jsp:include>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
    <h3 class="fw-bold text-primary mb-0"><i class="bi bi-calendar3"></i> Quản lý Toàn bộ Lịch hẹn</h3>
    <div class="btn-group">
        <a href="${pageContext.request.contextPath}/admin/appointments" class="btn btn-sm ${empty selectedStatus ? 'btn-primary' : 'btn-outline-primary'}">Tất cả</a>
        <a href="${pageContext.request.contextPath}/admin/appointments?status=CONFIRMED" class="btn btn-sm ${selectedStatus == 'CONFIRMED' ? 'btn-primary' : 'btn-outline-primary'}">Đã xác nhận</a>
        <a href="${pageContext.request.contextPath}/admin/appointments?status=CHECKED_IN" class="btn btn-sm ${selectedStatus == 'CHECKED_IN' ? 'btn-primary' : 'btn-outline-primary'}">Đã Check-in</a>
        <a href="${pageContext.request.contextPath}/admin/appointments?status=COMPLETED" class="btn btn-sm ${selectedStatus == 'COMPLETED' ? 'btn-primary' : 'btn-outline-primary'}">Hoàn thành</a>
        <a href="${pageContext.request.contextPath}/admin/appointments?status=CANCELLED" class="btn btn-sm ${selectedStatus == 'CANCELLED' ? 'btn-primary' : 'btn-outline-primary'}">Đã hủy</a>
    </div>
</div>

<c:if test="${param.updated == '1'}">
    <div class="alert alert-success">Đã cập nhật trạng thái lịch hẹn.</div>
</c:if>

<div class="card shadow-sm">
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead class="table-light">
                <tr>
                    <th>Mã lịch</th>
                    <th>Bệnh nhân</th>
                    <th>Bác sĩ</th>
                    <th>Ngày & Giờ</th>
                    <th>Trạng thái</th>
                    <th class="text-end">Cập nhật nhanh</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="a" items="${appointments}">
                    <tr>
                        <td><b>${a.bookingCode}</b>
                            <c:if test="${a.queueNumber != null}"><span class="badge bg-dark">STT #${a.queueNumber}</span></c:if>
                        </td>
                        <td><c:out value="${a.patientName}"/><br><small class="text-muted">${a.patientPhone}</small></td>
                        <td><c:out value="${a.doctorName}"/><br><small class="text-muted">${a.specialtyName}</small></td>
                        <td>${a.appointmentDate}<br><small class="text-primary">${a.slotLabel}</small></td>
                        <td><span class="badge ${a.statusBadgeClass}">${a.statusLabel}</span></td>
                        <td class="text-end">
                            <c:if test="${a.status == 'PENDING' || a.status == 'CONFIRMED'}">
                                <form action="${pageContext.request.contextPath}/admin/appointments" method="post" class="d-inline">
                                    <input type="hidden" name="id" value="${a.id}">
                                    <input type="hidden" name="status" value="CANCELLED">
                                    <button type="submit" class="btn btn-sm btn-outline-danger" onclick="return confirm('Hủy lịch này?')">Hủy lịch</button>
                                </form>
                            </c:if>
                            <c:if test="${a.hasRecord}">
                                <a href="${pageContext.request.contextPath}/prescription-pdf?appointmentId=${a.id}" target="_blank" class="btn btn-sm btn-outline-primary">PDF</a>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
