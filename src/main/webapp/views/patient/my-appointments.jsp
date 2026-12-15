<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="util.VietQRUtil" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Lịch hẹn của tôi - ClinicCare"/></jsp:include>

<div class="d-flex justify-content-between align-items-center mb-3">
    <h3 class="fw-bold text-primary mb-0"><i class="bi bi-calendar-event"></i> Lịch hẹn khám của tôi</h3>
    <a href="${pageContext.request.contextPath}/patient/booking" class="btn btn-primary">+ Đặt lịch mới</a>
</div>

<c:if test="${not empty param.booked}">
    <div class="alert alert-success">
        Đặt lịch thành công! Mã lịch hẹn của bạn là <b><c:out value="${param.booked}"/></b>. Hãy bấm nút <b>Mã QR</b> để đưa lễ tân Check-in khi tới khám.
    </div>
</c:if>
<c:if test="${param.cancelled == '1'}">
    <div class="alert alert-warning">Đã hủy lịch hẹn thành công.</div>
</c:if>
<c:if test="${param.reviewed == '1'}">
    <div class="alert alert-success">Cảm ơn bạn đã gửi đánh giá cho bác sĩ!</div>
</c:if>

<div class="card shadow-sm">
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead class="table-light">
                <tr>
                    <th>Mã lịch</th>
                    <th>Người khám</th>
                    <th>Bác sĩ & Khoa</th>
                    <th>Thời gian</th>
                    <th>Trạng thái</th>
                    <th class="text-end">Thao tác</th>
                </tr>
            </thead>
            <tbody>
                <c:if test="${empty appointments}">
                    <tr><td colspan="6" class="text-center py-4 text-muted">Bạn chưa có lịch hẹn nào.</td></tr>
                </c:if>
                <c:forEach var="a" items="${appointments}">
                    <tr>
                        <td>
                            <b class="text-primary">${a.bookingCode}</b>
                            <c:if test="${a.queueNumber != null}">
                                <div class="badge bg-dark">STT #${a.queueNumber}</div>
                            </c:if>
                        </td>
                        <td>
                            <div class="fw-semibold"><c:out value="${a.patientName}"/></div>
                            <small class="text-muted">${a.relationship}</small>
                        </td>
                        <td>
                            <div class="fw-semibold"><c:out value="${a.doctorName}"/></div>
                            <small class="text-muted"><c:out value="${a.specialtyName}"/> • ${a.roomNumber}</small>
                        </td>
                        <td>
                            <div>${a.appointmentDate}</div>
                            <small class="text-primary fw-semibold">${a.slotLabel}</small>
                        </td>
                        <td><span class="badge ${a.statusBadgeClass}">${a.statusLabel}</span></td>
                        <td class="text-end">
                            <div class="d-flex justify-content-end flex-wrap gap-1">
                                <c:if test="${a.status == 'PENDING' || a.status == 'CONFIRMED' || a.status == 'CHECKED_IN'}">
                                    <button type="button" class="btn btn-sm btn-outline-primary"
                                            onclick="showQr('${a.bookingCode}', '${a.doctorName}', '${a.appointmentDate} ${a.slotLabel}')">
                                        <i class="bi bi-qr-code"></i> Mã QR
                                    </button>
                                </c:if>
                                <c:if test="${a.status == 'PENDING' || a.status == 'CONFIRMED'}">
                                    <form action="${pageContext.request.contextPath}/patient/appointments" method="post"
                                          onsubmit="return confirm('Bạn chắc chắn muốn hủy lịch ${a.bookingCode}?')">
                                        <input type="hidden" name="action" value="cancel">
                                        <input type="hidden" name="id" value="${a.id}">
                                        <button type="submit" class="btn btn-sm btn-outline-danger">Hủy</button>
                                    </form>
                                </c:if>
                                <c:if test="${a.hasRecord}">
                                    <a href="${pageContext.request.contextPath}/patient/record?appointmentId=${a.id}" class="btn btn-sm btn-success">
                                        <i class="bi bi-file-medical"></i> Bệnh án
                                    </a>
                                </c:if>
                                <c:if test="${a.status == 'COMPLETED' && !a.hasReview}">
                                    <button type="button" class="btn btn-sm btn-warning"
                                            onclick="openReview(${a.id}, '${a.doctorName}')">
                                        ★ Đánh giá
                                    </button>
                                </c:if>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
</div>

<!-- Modal Ma QR Check-in -->
<div class="modal fade" id="qrModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered modal-sm">
        <div class="modal-content text-center p-3">
            <h5 class="fw-bold text-primary">Mã QR Check-in</h5>
            <p class="small text-muted mb-2" id="qrInfo"></p>
            <img id="qrImg" src="" alt="QR Check-in" class="img-fluid mx-auto mb-2" style="max-width: 190px;">
            <div class="fw-bold fs-5" id="qrCodeText"></div>
            <button type="button" class="btn btn-secondary btn-sm mt-3" data-bs-dismiss="modal">Đóng</button>
        </div>
    </div>
</div>

<!-- Modal Danh gia bac si -->
<div class="modal fade" id="reviewModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <form class="modal-content" action="${pageContext.request.contextPath}/patient/review" method="post">
            <div class="modal-header">
                <h5 class="modal-title fw-bold">Đánh giá Bác sĩ</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <input type="hidden" name="appointmentId" id="rvApptId">
                <p class="mb-2">Bác sĩ: <b id="rvDoctorName"></b></p>
                <div class="mb-3">
                    <label class="form-label">Số sao (1 - 5)</label>
                    <select name="rating" class="form-select">
                        <option value="5">★★★★★ - Rất hài lòng</option>
                        <option value="4">★★★★ - Hài lòng</option>
                        <option value="3">★★★ - Bình thường</option>
                        <option value="2">★★ - Chưa tốt</option>
                        <option value="1">★ - Rất tệ</option>
                    </select>
                </div>
                <div class="mb-2">
                    <label class="form-label">Nhận xét</label>
                    <textarea name="comment" rows="3" class="form-control" required placeholder="Chia sẻ trải nghiệm khám của bạn..."></textarea>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy</button>
                <button type="submit" class="btn btn-primary">Gửi đánh giá</button>
            </div>
        </form>
    </div>
</div>

<script>
    function showQr(code, doctor, time) {
        document.getElementById('qrCodeText').textContent = code;
        document.getElementById('qrInfo').textContent = doctor + ' • ' + time;
        document.getElementById('qrImg').src = 'https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=' + encodeURIComponent(code);
        new bootstrap.Modal(document.getElementById('qrModal')).show();
    }
    function openReview(apptId, doctorName) {
        document.getElementById('rvApptId').value = apptId;
        document.getElementById('rvDoctorName').textContent = doctorName;
        new bootstrap.Modal(document.getElementById('reviewModal')).show();
    }
</script>

<jsp:include page="/views/common/footer.jsp"/>
