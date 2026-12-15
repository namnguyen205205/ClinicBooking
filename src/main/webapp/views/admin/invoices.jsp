<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="util.VietQRUtil" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Quản lý Hóa đơn & Thanh toán VietQR"/></jsp:include>

<div class="d-flex justify-content-between align-items-center mb-3">
    <h3 class="fw-bold text-primary mb-0"><i class="bi bi-receipt"></i> Quản lý Hóa đơn & Thanh toán VietQR</h3>
    <a href="${pageContext.request.contextPath}/admin/export-excel" class="btn btn-success">
        <i class="bi bi-file-earmark-excel"></i> Xuất Excel
    </a>
</div>

<c:if test="${param.paid == '1'}">
    <div class="alert alert-success">Đã xác nhận thanh toán hóa đơn thành công!</div>
</c:if>

<div class="card shadow-sm">
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead class="table-light">
                <tr>
                    <th>Mã lịch</th>
                    <th>Bệnh nhân</th>
                    <th>Phí khám</th>
                    <th>Dịch vụ</th>
                    <th>Tiền thuốc</th>
                    <th>Tổng cộng</th>
                    <th>Trạng thái</th>
                    <th class="text-end">Thu tiền</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="inv" items="${invoices}">
                    <tr>
                        <td><b>${inv.bookingCode}</b><br><small class="text-muted">${inv.appointmentDate}</small></td>
                        <td><c:out value="${inv.patientName}"/><br><small class="text-muted"><c:out value="${inv.doctorName}"/></small></td>
                        <td><fmt:formatNumber value="${inv.consultationFee}" type="number"/> đ</td>
                        <td><fmt:formatNumber value="${inv.serviceFee}" type="number"/> đ</td>
                        <td><fmt:formatNumber value="${inv.medicineFee}" type="number"/> đ</td>
                        <td class="fw-bold text-primary"><fmt:formatNumber value="${inv.totalAmount}" type="number"/> đ</td>
                        <td>
                            <c:choose>
                                <c:when test="${inv.paymentStatus == 'PAID'}">
                                    <span class="badge bg-success">ĐÃ THU (${inv.paymentMethod})</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="badge bg-warning text-dark">CHƯA THANH TOÁN</span>
                                </c:otherwise>
                            </c:choose>
                        </td>
                        <td class="text-end">
                            <c:if test="${inv.paymentStatus == 'UNPAID'}">
                                <button type="button" class="btn btn-sm btn-primary"
                                        onclick="openVietQr(${inv.id}, '${inv.bookingCode}', ${inv.totalAmount}, '${inv.patientName}')">
                                    <i class="bi bi-qr-code"></i> VietQR
                                </button>
                                <form action="${pageContext.request.contextPath}/admin/invoices" method="post" class="d-inline">
                                    <input type="hidden" name="id" value="${inv.id}">
                                    <input type="hidden" name="paymentMethod" value="CASH">
                                    <button type="submit" class="btn btn-sm btn-success">Thu Tiền mặt</button>
                                </form>
                            </c:if>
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
        <div class="modal-content text-center p-4">
            <h5 class="fw-bold text-primary">Quét mã VietQR để thanh toán</h5>
            <p class="small text-muted mb-2" id="vqPatient"></p>
            <img id="vqImg" src="" alt="VietQR" class="img-fluid mx-auto rounded shadow-sm mb-3" style="max-width: 280px;">
            <form action="${pageContext.request.contextPath}/admin/invoices" method="post">
                <input type="hidden" name="id" id="vqInvoiceId">
                <input type="hidden" name="paymentMethod" value="VIETQR">
                <div class="d-flex justify-content-center gap-2">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Đóng</button>
                    <button type="submit" class="btn btn-success fw-semibold">Xác nhận đã nhận tiền (VietQR)</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    function openVietQr(invId, code, amount, patient) {
        document.getElementById('vqInvoiceId').value = invId;
        document.getElementById('vqPatient').textContent = patient + ' • Mã ' + code + ' • ' + amount.toLocaleString('vi-VN') + ' VNĐ';
        const info = encodeURIComponent('THANHTOAN ' + code);
        const name = encodeURIComponent('PHONG KHAM CLINICCARE');
        document.getElementById('vqImg').src = 'https://img.vietqr.io/image/MB-0123456789-compact2.png?amount=' + amount + '&addInfo=' + info + '&accountName=' + name;
        new bootstrap.Modal(document.getElementById('vietQrModal')).show();
    }
</script>

<jsp:include page="/views/common/footer.jsp"/>
