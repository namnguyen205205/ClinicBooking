<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Viện phí & Thu ngân · Phòng khám Minh Tâm"/></jsp:include>

<div class="page-header">
    <div>
        <h1 class="page-title">Quầy thu ngân & Quyết toán viện phí</h1>
        <p class="page-subtitle">Thu viện phí theo bảng kê bác sĩ đã hoàn tất (Tiền mặt hoặc chuyển khoản VietQR)</p>
    </div>
    <a href="${pageContext.request.contextPath}/admin/export-excel" class="btn btn-outline-primary">
        <i class="bi bi-download me-1"></i> Xuất sổ thu ngân (.xlsx)
    </a>
</div>

<c:if test="${param.paid == '1'}">
    <div class="alert alert-success py-2 small">Đã ghi nhận thu viện phí thành công.</div>
</c:if>

<div class="d-flex gap-1 mb-3">
    <button type="button" class="btn btn-sm btn-primary inv-filter-btn" onclick="filterInv('ALL', this)">Tất cả hóa đơn</button>
    <button type="button" class="btn btn-sm btn-outline-secondary inv-filter-btn" onclick="filterInv('UNPAID', this)">Chờ thu tiền</button>
    <button type="button" class="btn btn-sm btn-outline-secondary inv-filter-btn" onclick="filterInv('PAID', this)">Đã quyết toán</button>
</div>

<div class="card">
    <div class="table-responsive">
        <table class="table table-hover">
            <thead>
                <tr>
                    <th>Mã phiếu</th>
                    <th>Người bệnh / Bác sĩ</th>
                    <th class="text-end">Công khám</th>
                    <th class="text-end">Dịch vụ</th>
                    <th class="text-end">Tiền thuốc</th>
                    <th class="text-end">Tổng thu</th>
                    <th>Trạng thái</th>
                    <th class="text-end">Thu ngân</th>
                </tr>
            </thead>
            <tbody>
                <c:if test="${empty invoices}">
                    <tr><td colspan="8" class="text-center py-4 text-muted">Chưa phát sinh bảng kê viện phí nào.</td></tr>
                </c:if>
                <c:forEach var="inv" items="${invoices}">
                    <tr class="inv-row" data-status="${inv.paymentStatus}">
                        <td class="num">
                            <b><c:out value="${inv.bookingCode}"/></b>
                            <div class="small text-muted">${inv.appointmentDate}</div>
                        </td>
                        <td>
                            <div class="fw-semibold"><c:out value="${inv.patientName}"/></div>
                            <div class="small text-muted"><c:out value="${inv.doctorName}"/> · <c:out value="${inv.specialtyName}"/></div>
                        </td>
                        <td class="text-end price-text"><fmt:formatNumber value="${inv.consultationFee}" type="number"/> đ</td>
                        <td class="text-end price-text"><fmt:formatNumber value="${inv.serviceFee}" type="number"/> đ</td>
                        <td class="text-end price-text"><fmt:formatNumber value="${inv.medicineFee}" type="number"/> đ</td>
                        <td class="text-end fw-bold price-text" style="color:#143247;">
                            <fmt:formatNumber value="${inv.totalAmount}" type="number"/> đ
                        </td>
                        <td>
                            <c:choose>
                                <c:when test="${inv.paymentStatus == 'PAID'}">
                                    <span class="status-badge status-completed">
                                        Đã thu (${inv.paymentMethod == 'VIETQR' ? 'Chuyển khoản' : 'Tiền mặt'})
                                    </span>
                                </c:when>
                                <c:otherwise>
                                    <span class="status-badge status-pending">Chờ thu tiền</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="text-end">
                            <c:choose>
                                <c:when test="${inv.paymentStatus == 'UNPAID'}">
                                    <div class="d-flex justify-content-end gap-1">
                                        <button type="button" class="btn btn-sm btn-outline-primary"
                                                data-id="${inv.id}"
                                                data-code="${fn:escapeXml(inv.bookingCode)}"
                                                data-amount="${inv.totalAmount}"
                                                data-patient="${fn:escapeXml(inv.patientName)}"
                                                onclick="openVietQr(this.dataset.id, this.dataset.code, Number(this.dataset.amount), this.dataset.patient)">
                                            Mã QR
                                        </button>
                                        <form action="${pageContext.request.contextPath}/admin/invoices" method="post" class="d-inline"
                                              onsubmit="return confirm('Xác nhận đã thu tiền mặt cho phiếu ${inv.bookingCode}?')">
                                            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                            <input type="hidden" name="id" value="${inv.id}">
                                            <input type="hidden" name="paymentMethod" value="CASH">
                                            <button type="submit" class="btn btn-sm btn-primary">Thu tiền mặt</button>
                                        </form>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <a href="${pageContext.request.contextPath}/prescription-pdf?appointmentId=${inv.appointmentId}"
                                       target="_blank" class="btn btn-sm btn-outline-secondary">Đơn PDF</a>
                                </c:otherwise>
                            </c:choose>
                        </td>
                    </tr>
                </c:forEach>
            </tbody>
        </table>
    </div>
</div>

<!-- Modal VietQR -->
<div class="modal fade" id="vietQrModal" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content p-3 text-center">
            <h5 class="h6 fw-bold mb-1" style="color:#143247;">Chuyển khoản thanh toán viện phí (VietQR)</h5>
            <p class="small text-muted mb-2" id="vqPatient"></p>
            <div class="alert alert-warning small py-2">
                Tài khoản minh họa phục vụ đồ án — không chuyển tiền thật. Chỉ bấm xác nhận sau khi đối soát.
            </div>
            <img id="vqImg" src="" alt="Mã VietQR thanh toán" class="img-fluid mx-auto border rounded mb-3" style="max-width: 260px;">
            <form action="${pageContext.request.contextPath}/admin/invoices" method="post">
                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                <input type="hidden" name="id" id="vqInvoiceId">
                <input type="hidden" name="paymentMethod" value="VIETQR">
                <div class="d-flex justify-content-center gap-2">
                    <button type="button" class="btn btn-sm btn-outline-secondary" data-bs-dismiss="modal">Đóng</button>
                    <button type="submit" class="btn btn-sm btn-primary">Xác nhận đã nhận chuyển khoản</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    function openVietQr(invId, code, amount, patient) {
        document.getElementById('vqInvoiceId').value = invId;
        document.getElementById('vqPatient').textContent = patient + ' · Phiếu ' + code + ' · Số tiền: ' + amount.toLocaleString('vi-VN') + ' đ';
        const info = encodeURIComponent('THANHTOAN ' + code);
        const name = encodeURIComponent('PHONG KHAM MINH TAM');
        document.getElementById('vqImg').src = 'https://img.vietqr.io/image/MB-0123456789-compact2.png?amount=' + amount + '&addInfo=' + info + '&accountName=' + name;
        new bootstrap.Modal(document.getElementById('vietQrModal')).show();
    }
    function filterInv(mode, btn) {
        document.querySelectorAll('.inv-filter-btn').forEach(b => {
            b.classList.remove('btn-primary');
            b.classList.add('btn-outline-secondary');
        });
        btn.classList.remove('btn-outline-secondary');
        btn.classList.add('btn-primary');
        document.querySelectorAll('.inv-row').forEach(r => {
            r.style.display = (mode === 'ALL' || r.dataset.status === mode) ? '' : 'none';
        });
    }
</script>

<jsp:include page="/views/common/footer.jsp"/>
