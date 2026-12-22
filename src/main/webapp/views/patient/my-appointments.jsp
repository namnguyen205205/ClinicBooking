<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Phiếu hẹn của tôi · Phòng khám Minh Tâm"/></jsp:include>

<div class="page-header">
    <div>
        <h1 class="page-title">Phiếu hẹn khám của tôi</h1>
        <p class="page-subtitle">Theo dõi trạng thái lịch hẹn, lấy mã tiếp đón tại quầy và xem kết quả sau khi khám</p>
    </div>
    <a href="${pageContext.request.contextPath}/patient/booking" class="btn btn-primary">+ Đặt lịch khám mới</a>
</div>

<c:if test="${not empty param.booked}">
    <div class="alert alert-success py-2 small">
        Đã ghi nhận lịch hẹn mã <b><c:out value="${param.booked}"/></b>. Khi đến phòng khám, bạn đọc số điện thoại hoặc mở <b>Phiếu hẹn</b> đưa quầy tiếp đón để nhận số thứ tự.
    </div>
</c:if>
<c:if test="${param.cancelled == '1'}">
    <div class="alert alert-warning py-2 small">Đã hủy phiếu hẹn theo yêu cầu của bạn.</div>
</c:if>
<c:if test="${param.reviewed == '1'}">
    <div class="alert alert-success py-2 small">Đã gửi nhận xét buổi khám. Cảm ơn ý kiến đóng góp của bạn.</div>
</c:if>

<div class="d-flex flex-wrap gap-1 mb-3" role="tablist" aria-label="Lọc danh sách phiếu hẹn">
    <button type="button" class="btn btn-sm btn-primary appt-filter-btn" data-filter="ALL" onclick="filterAppts('ALL', this)">Tất cả</button>
    <button type="button" class="btn btn-sm btn-outline-secondary appt-filter-btn" data-filter="UPCOMING" onclick="filterAppts('UPCOMING', this)">Sắp tới / Chờ khám</button>
    <button type="button" class="btn btn-sm btn-outline-secondary appt-filter-btn" data-filter="COMPLETED" onclick="filterAppts('COMPLETED', this)">Đã khám xong</button>
    <button type="button" class="btn btn-sm btn-outline-secondary appt-filter-btn" data-filter="CANCELLED" onclick="filterAppts('CANCELLED', this)">Đã hủy</button>
</div>

<div class="card">
    <div class="table-responsive">
        <table class="table table-hover">
            <thead>
                <tr>
                    <th>Mã phiếu</th>
                    <th>Người khám</th>
                    <th>Bác sĩ & Phòng</th>
                    <th>Ngày & Giờ hẹn</th>
                    <th>Trạng thái</th>
                    <th class="text-end">Thao tác</th>
                </tr>
            </thead>
            <tbody id="apptTableBody">
                <c:if test="${empty appointments}">
                    <tr><td colspan="6" class="text-center py-4 text-muted">Bạn chưa có phiếu hẹn khám nào.</td></tr>
                </c:if>
                <c:forEach var="a" items="${appointments}">
                    <tr class="appt-row" data-status="${a.status}">
                        <td>
                            <div class="fw-bold num" style="color:#143247;"><c:out value="${a.bookingCode}"/></div>
                            <c:if test="${a.queueNumber != null}">
                                <span class="small fw-semibold text-primary">Số thứ tự: #${a.queueNumber}</span>
                            </c:if>
                        </td>
                        <td>
                            <div class="fw-semibold"><c:out value="${a.patientName}"/></div>
                            <div class="small text-muted">${a.relationshipLabel}</div>
                        </td>
                        <td>
                            <div class="fw-semibold"><c:out value="${a.doctorName}"/></div>
                            <div class="small text-muted"><c:out value="${a.specialtyName}"/> · Phòng <b class="text-dark"><c:out value="${a.roomNumber}"/></b></div>
                        </td>
                        <td class="num">
                            <div>${a.appointmentDate}</div>
                            <div class="small fw-semibold text-primary"><c:out value="${a.slotLabel}"/></div>
                        </td>
                        <td>
                            <span class="${a.statusBadgeClass}">${a.statusLabel}</span>
                            <c:if test="${a.status == 'CANCELLED' && not empty a.cancelReason}">
                                <div class="small text-muted mt-1" style="max-width:170px;"><c:out value="${a.cancelReason}"/></div>
                            </c:if>
                        </td>
                        <td class="text-end">
                            <div class="d-flex justify-content-end flex-wrap gap-1">
                                <c:if test="${a.status == 'PENDING' || a.status == 'CONFIRMED' || a.status == 'CHECKED_IN'}">
                                    <button type="button" class="btn btn-sm btn-outline-primary"
                                            data-code="${fn:escapeXml(a.bookingCode)}"
                                            data-patient="${fn:escapeXml(a.patientName)}"
                                            data-doctor="${fn:escapeXml(a.doctorName)}"
                                            data-room="${fn:escapeXml(a.roomNumber)}"
                                            data-time="${a.appointmentDate} (${fn:escapeXml(a.slotLabel)})"
                                            onclick="showSlip(this.dataset)">
                                        Phiếu hẹn / QR
                                    </button>
                                </c:if>
                                <c:if test="${a.status == 'PENDING' || a.status == 'CONFIRMED'}">
                                    <button type="button" class="btn btn-sm btn-outline-danger"
                                            data-id="${a.id}"
                                            data-code="${fn:escapeXml(a.bookingCode)}"
                                            onclick="openCancelModal(this.dataset.id, this.dataset.code)">
                                        Hủy hẹn
                                    </button>
                                </c:if>
                                <c:if test="${a.hasRecord}">
                                    <a href="${pageContext.request.contextPath}/patient/record?appointmentId=${a.id}" class="btn btn-sm btn-primary">
                                        Kết quả & Đơn thuốc
                                    </a>
                                </c:if>
                                <c:if test="${a.status == 'COMPLETED' && !a.hasReview}">
                                    <button type="button" class="btn btn-sm btn-outline-secondary"
                                            data-id="${a.id}"
                                            data-doctor="${fn:escapeXml(a.doctorName)}"
                                            onclick="openReview(this.dataset.id, this.dataset.doctor)">
                                        Gửi nhận xét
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

<!-- Modal Phieu hen & QR -->
<div class="modal fade" id="qrModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered modal-sm">
        <div class="modal-content p-3">
            <div class="text-center border-bottom pb-2 mb-2">
                <div class="small text-muted fw-semibold">PHÒNG KHÁM ĐA KHOA MINH TÂM</div>
                <div class="fw-bold" style="color:#143247;">PHIẾU HẸN KHÁM BỆNH</div>
            </div>
            <img id="qrImg" src="" alt="Mã QR tiếp đón" class="img-fluid mx-auto my-1" style="max-width: 170px;">
            <div class="text-center fw-bold fs-6 num mb-2" id="qrCodeText"></div>
            <div class="small border-top pt-2">
                <div>Người khám: <b id="qrPatient"></b></div>
                <div>Bác sĩ: <b id="qrDoctor"></b></div>
                <div>Phòng khám: <b id="qrRoom"></b></div>
                <div>Giờ hẹn: <b id="qrTime"></b></div>
            </div>
            <div class="small text-muted mt-2">Đưa mã này tại quầy tiếp đón trước giờ hẹn 10 phút để nhận số thứ tự.</div>
            <button type="button" class="btn btn-secondary btn-sm w-100 mt-3" data-bs-dismiss="modal">Đóng</button>
        </div>
    </div>
</div>

<!-- Modal Huy lich hen -->
<div class="modal fade" id="cancelModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <form class="modal-content" action="${pageContext.request.contextPath}/patient/appointments" method="post">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
            <input type="hidden" name="action" value="cancel">
            <input type="hidden" name="id" id="cancelApptId">
            <div class="modal-header py-2">
                <h5 class="modal-title h6 fw-bold">Hủy phiếu hẹn <span id="cancelCodeLabel"></span></h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <label class="form-label">Lý do hủy hẹn (tùy chọn)</label>
                <input type="text" name="reason" class="form-control" maxlength="255" placeholder="Ví dụ: Bận công tác, muốn đổi sang ngày khác...">
                <div class="small text-muted mt-2">Lưu ý: Chỉ hủy được các phiếu hẹn chưa đến giờ khám.</div>
            </div>
            <div class="modal-footer py-2">
                <button type="button" class="btn btn-sm btn-outline-secondary" data-bs-dismiss="modal">Giữ lại lịch</button>
                <button type="submit" class="btn btn-sm btn-danger">Xác nhận hủy hẹn</button>
            </div>
        </form>
    </div>
</div>

<!-- Modal Danh gia bac si -->
<div class="modal fade" id="reviewModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <form class="modal-content" action="${pageContext.request.contextPath}/patient/review" method="post">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
            <div class="modal-header py-2">
                <h5 class="modal-title h6 fw-bold">Nhận xét buổi khám</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <input type="hidden" name="appointmentId" id="rvApptId">
                <p class="small mb-2">Bác sĩ phụ trách: <b id="rvDoctorName"></b></p>
                <div class="mb-3">
                    <label class="form-label">Mức độ hài lòng</label>
                    <select name="rating" class="form-select">
                        <option value="5">5 / 5 - Rất hài lòng</option>
                        <option value="4">4 / 5 - Hài lòng</option>
                        <option value="3">3 / 5 - Bình thường</option>
                        <option value="2">2 / 5 - Cần cải thiện</option>
                        <option value="1">1 / 5 - Không hài lòng</option>
                    </select>
                </div>
                <div>
                    <label class="form-label">Ý kiến chi tiết</label>
                    <textarea name="comment" rows="3" class="form-control" required placeholder="Nhận xét về thái độ tư vấn, thời gian chờ khám..."></textarea>
                </div>
            </div>
            <div class="modal-footer py-2">
                <button type="button" class="btn btn-sm btn-outline-secondary" data-bs-dismiss="modal">Đóng</button>
                <button type="submit" class="btn btn-sm btn-primary">Gửi nhận xét</button>
            </div>
        </form>
    </div>
</div>

<script>
    function showSlip(ds) {
        document.getElementById('qrCodeText').textContent = ds.code;
        document.getElementById('qrPatient').textContent = ds.patient;
        document.getElementById('qrDoctor').textContent = ds.doctor;
        document.getElementById('qrRoom').textContent = ds.room;
        document.getElementById('qrTime').textContent = ds.time;
        document.getElementById('qrImg').src = 'https://api.qrserver.com/v1/create-qr-code/?size=180x180&data=' + encodeURIComponent(ds.code);
        new bootstrap.Modal(document.getElementById('qrModal')).show();
    }
    function openCancelModal(id, code) {
        document.getElementById('cancelApptId').value = id;
        document.getElementById('cancelCodeLabel').textContent = code;
        new bootstrap.Modal(document.getElementById('cancelModal')).show();
    }
    function openReview(apptId, doctorName) {
        document.getElementById('rvApptId').value = apptId;
        document.getElementById('rvDoctorName').textContent = doctorName;
        new bootstrap.Modal(document.getElementById('reviewModal')).show();
    }
    function filterAppts(mode, btn) {
        document.querySelectorAll('.appt-filter-btn').forEach(b => {
            b.classList.remove('btn-primary');
            b.classList.add('btn-outline-secondary');
        });
        btn.classList.remove('btn-outline-secondary');
        btn.classList.add('btn-primary');

        document.querySelectorAll('.appt-row').forEach(row => {
            const st = row.dataset.status;
            let show = true;
            if (mode === 'UPCOMING') show = (st === 'PENDING' || st === 'CONFIRMED' || st === 'CHECKED_IN');
            else if (mode !== 'ALL') show = (st === mode);
            row.style.display = show ? '' : 'none';
        });
    }
</script>

<jsp:include page="/views/common/footer.jsp"/>
