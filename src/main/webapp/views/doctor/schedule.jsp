<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Lịch khám Bác sĩ - ClinicCare"/></jsp:include>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-3 gap-2">
    <div>
        <h3 class="fw-bold text-primary mb-0"><i class="bi bi-clipboard2-check"></i> Lịch khám — <c:out value="${doctor.fullName}"/></h3>
        <small class="text-muted">${doctor.specialtyName} • Phòng ${doctor.roomNumber}</small>
    </div>
    <form action="${pageContext.request.contextPath}/doctor/schedule" method="get" class="d-flex gap-2">
        <input type="date" name="date" value="${selectedDate}" class="form-control">
        <button type="submit" class="btn btn-primary">Xem theo ngày</button>
        <a href="${pageContext.request.contextPath}/doctor/schedule?all=1" class="btn btn-outline-secondary">Tất cả</a>
    </form>
</div>

<c:if test="${param.saved == '1'}">
    <div class="alert alert-success">Đã lưu kết quả khám, trừ tồn kho thuốc và tạo hóa đơn thành công!</div>
</c:if>

<div class="card shadow-sm">
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead class="table-light">
                <tr>
                    <th>STT / Mã</th>
                    <th>Bệnh nhân</th>
                    <th>Ngày & Giờ</th>
                    <th>Triệu chứng</th>
                    <th>Trạng thái</th>
                    <th class="text-end">Thao tác</th>
                </tr>
            </thead>
            <tbody>
                <c:if test="${empty appointments}">
                    <tr><td colspan="6" class="text-center py-4 text-muted">Không có bệnh nhân hẹn khám trong ngày này.</td></tr>
                </c:if>
                <c:forEach var="a" items="${appointments}">
                    <tr>
                        <td>
                            <c:if test="${a.queueNumber != null}">
                                <span class="badge bg-primary fs-6 me-1">#${a.queueNumber}</span>
                            </c:if>
                            <b>${a.bookingCode}</b>
                        </td>
                        <td>
                            <div class="fw-semibold"><c:out value="${a.patientName}"/></div>
                            <small class="text-muted">${a.patientPhone}</small>
                        </td>
                        <td>
                            <div>${a.appointmentDate}</div>
                            <small class="text-primary fw-semibold">${a.slotLabel}</small>
                        </td>
                        <td class="small"><c:out value="${a.symptoms}"/></td>
                        <td><span class="badge ${a.statusBadgeClass}">${a.statusLabel}</span></td>
                        <td class="text-end">
                            <c:choose>
                                <c:when test="${a.status == 'COMPLETED'}">
                                    <a href="${pageContext.request.contextPath}/prescription-pdf?appointmentId=${a.id}" target="_blank" class="btn btn-sm btn-outline-danger">
                                        <i class="bi bi-file-earmark-pdf"></i> In đơn PDF
                                    </a>
                                </c:when>
                                <c:when test="${a.status != 'CANCELLED'}">
                                    <a href="${pageContext.request.contextPath}/doctor/exam?appointmentId=${a.id}" class="btn btn-sm btn-primary">
                                        <i class="bi bi-stethoscope"></i> Khám & Kê đơn
                                    </a>
                                </c:when>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
