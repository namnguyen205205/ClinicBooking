<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Bàn khám Bác sĩ · ${doctor.fullName}"/></jsp:include>

<div class="page-header">
    <div>
        <h1 class="page-title">Danh sách bệnh nhân — <c:out value="${doctor.fullName}"/></h1>
        <p class="page-subtitle">Chuyên khoa: <b><c:out value="${doctor.specialtyName}"/></b> · Phòng làm việc: <b><c:out value="${doctor.roomNumber}"/></b></p>
    </div>
    <form action="${pageContext.request.contextPath}/doctor/schedule" method="get" class="d-flex flex-wrap gap-2 align-items-center">
        <input type="date" name="date" value="${selectedDate}" class="form-control form-control-sm" style="width:auto;">
        <button type="submit" class="btn btn-sm btn-primary">Xem theo ngày</button>
        <a href="${pageContext.request.contextPath}/doctor/schedule?date=${todayStr}" class="btn btn-sm btn-outline-primary">Hôm nay</a>
        <a href="${pageContext.request.contextPath}/doctor/schedule?all=1" class="btn btn-sm ${showAll ? 'btn-secondary' : 'btn-outline-secondary'}">Tất cả lịch</a>
    </form>
</div>

<c:if test="${param.saved == '1'}">
    <div class="alert alert-success py-2 small">Đã lưu hồ sơ bệnh án, xuất đơn thuốc và chuyển bảng kê viện phí sang quầy thu ngân.</div>
</c:if>
<c:if test="${param.notCheckedIn == '1'}">
    <div class="alert alert-warning py-2 small">Bệnh nhân chưa làm thủ tục nhận số tại quầy tiếp đón nên chưa thể mở phiếu khám.</div>
</c:if>

<div class="row g-3 mb-3">
    <div class="col-sm-4">
        <div class="stat-strip-item">
            <div class="stat-label">Đang ngồi chờ trước phòng</div>
            <div class="stat-value" style="color:#b45309;">${waitingExamCount}</div>
        </div>
    </div>
    <div class="col-sm-4">
        <div class="stat-strip-item">
            <div class="stat-label">Đã đặt hẹn (chưa tới quầy)</div>
            <div class="stat-value">${notArrivedCount}</div>
        </div>
    </div>
    <div class="col-sm-4">
        <div class="stat-strip-item">
            <div class="stat-label">Đã khám hoàn tất</div>
            <div class="stat-value" style="color:#18794e;">${completedCount}</div>
        </div>
    </div>
</div>

<div class="card">
    <div class="table-responsive">
        <table class="table table-hover">
            <thead>
                <tr>
                    <th>Số TT / Mã phiếu</th>
                    <th>Thông tin bệnh nhân</th>
                    <th>Khung giờ</th>
                    <th>Triệu chứng đăng ký</th>
                    <th>Trạng thái</th>
                    <th class="text-end">Tác vụ</th>
                </tr>
            </thead>
            <tbody>
                <c:if test="${empty appointments}">
                    <tr><td colspan="6" class="text-center py-4 text-muted">Không có lịch khám nào trong danh sách đang chọn.</td></tr>
                </c:if>
                <c:forEach var="a" items="${appointments}">
                    <tr>
                        <td class="num">
                            <c:if test="${a.queueNumber != null}">
                                <span class="badge bg-primary me-1">STT #${a.queueNumber}</span>
                            </c:if>
                            <span class="fw-semibold"><c:out value="${a.bookingCode}"/></span>
                        </td>
                        <td>
                            <div class="fw-semibold"><c:out value="${a.patientName}"/></div>
                            <div class="small text-muted">
                                ${a.patientGenderLabel}
                                <c:if test="${a.patientDob != null}"> · NS: ${a.patientDob}</c:if>
                                · SĐT: <c:out value="${a.patientPhone}"/>
                            </div>
                        </td>
                        <td class="num">
                            <div>${a.appointmentDate}</div>
                            <div class="small fw-semibold text-primary"><c:out value="${a.slotLabel}"/></div>
                        </td>
                        <td class="small" style="max-width:260px;">
                            <div><c:out value="${a.symptoms}"/></div>
                            <c:if test="${not empty a.serviceName}">
                                <div class="text-muted mt-1">+ Kèm dịch vụ: <b><c:out value="${a.serviceName}"/></b></div>
                            </c:if>
                        </td>
                        <td><span class="${a.statusBadgeClass}">${a.statusLabel}</span></td>
                        <td class="text-end">
                            <c:choose>
                                <c:when test="${a.status == 'CHECKED_IN'}">
                                    <a href="${pageContext.request.contextPath}/doctor/exam?appointmentId=${a.id}" class="btn btn-sm btn-primary">
                                        Vào khám
                                    </a>
                                </c:when>
                                <c:when test="${a.status == 'COMPLETED'}">
                                    <div class="d-flex justify-content-end gap-1">
                                        <a href="${pageContext.request.contextPath}/doctor/exam?appointmentId=${a.id}" class="btn btn-sm btn-outline-primary">
                                            Xem hồ sơ
                                        </a>
                                        <a href="${pageContext.request.contextPath}/prescription-pdf?appointmentId=${a.id}" target="_blank" class="btn btn-sm btn-outline-secondary">
                                            In PDF
                                        </a>
                                    </div>
                                </c:when>
                                <c:when test="${a.status == 'CONFIRMED' || a.status == 'PENDING'}">
                                    <span class="small text-muted">Chờ tiếp đón</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="small text-muted">-</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
