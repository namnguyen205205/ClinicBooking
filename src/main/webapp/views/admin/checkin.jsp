<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Check-in Mã QR & Cấp Số thứ tự"/></jsp:include>

<h3 class="fw-bold text-primary mb-4"><i class="bi bi-qr-code-scan"></i> Quầy lễ tân — Check-in mã QR & Cấp số thứ tự</h3>

<div class="row g-4">
    <div class="col-lg-5">
        <div class="card shadow-sm p-4">
            <h5 class="fw-bold mb-3">Nhập hoặc Quét mã đặt lịch</h5>
            <c:if test="${not empty error}">
                <div class="alert alert-danger"><c:out value="${error}"/></div>
            </c:if>
            <c:if test="${not empty success}">
                <div class="alert alert-success fw-semibold"><c:out value="${success}"/></div>
            </c:if>
            <form action="${pageContext.request.contextPath}/admin/checkin" method="post">
                <div class="mb-3">
                    <label class="form-label">Mã đặt lịch (VD: <code>CLN20260004</code>)</label>
                    <input type="text" name="bookingCode" class="form-control form-control-lg text-uppercase"
                           placeholder="Quét QR hoặc nhập mã..." autofocus required>
                </div>
                <button type="submit" class="btn btn-primary btn-lg w-100">
                    <i class="bi bi-check2-square"></i> Xác nhận Check-in & Cấp STT
                </button>
            </form>

            <c:if test="${checkedAppt != null}">
                <div class="border rounded p-3 bg-light mt-4 text-center">
                    <div class="text-muted small">PHIẾU SỐ THỨ TỰ KHÁM</div>
                    <div class="display-4 fw-bold text-primary">#${checkedAppt.queueNumber}</div>
                    <div class="fw-bold fs-5"><c:out value="${checkedAppt.patientName}"/></div>
                    <div>Bác sĩ: <b><c:out value="${checkedAppt.doctorName}"/></b> — Phòng <b>${checkedAppt.roomNumber}</b></div>
                    <div class="small text-muted">${checkedAppt.appointmentDate} (${checkedAppt.slotLabel})</div>
                </div>
            </c:if>
        </div>
    </div>

    <div class="col-lg-7">
        <div class="card shadow-sm">
            <div class="card-header bg-white fw-bold">Danh sách bệnh nhân đã Check-in (Đang chờ khám)</div>
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light">
                        <tr>
                            <th>STT</th>
                            <th>Mã lịch</th>
                            <th>Bệnh nhân</th>
                            <th>Bác sĩ / Phòng</th>
                            <th>Giờ hẹn</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:if test="${empty todayList}">
                            <tr><td colspan="5" class="text-center py-4 text-muted">Chưa có bệnh nhân nào check-in.</td></tr>
                        </c:if>
                        <c:forEach var="a" items="${todayList}">
                            <tr>
                                <td><span class="badge bg-primary fs-6">#${a.queueNumber}</span></td>
                                <td><b>${a.bookingCode}</b></td>
                                <td><c:out value="${a.patientName}"/></td>
                                <td><c:out value="${a.doctorName}"/> <span class="badge bg-secondary">${a.roomNumber}</span></td>
                                <td>${a.appointmentDate} (${a.slotLabel})</td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
