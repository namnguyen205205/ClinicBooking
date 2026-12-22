<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Hồ sơ khám bệnh · ${appointment.bookingCode}"/></jsp:include>

<div class="page-header">
    <div>
        <h1 class="page-title">${readOnlyMode ? 'Hồ sơ ca khám đã hoàn tất' : 'Phiếu khám lâm sàng & Kê đơn thuốc'}</h1>
        <p class="page-subtitle">
            Mã phiếu: <b><c:out value="${appointment.bookingCode}"/></b>
            <c:if test="${appointment.queueNumber != null}"> · Số thứ tự: <b>#${appointment.queueNumber}</b></c:if>
            · Ngày khám: ${appointment.appointmentDate} (<c:out value="${appointment.slotLabel}"/>)
        </p>
    </div>
    <div class="d-flex gap-2">
        <c:if test="${readOnlyMode}">
            <a href="${pageContext.request.contextPath}/prescription-pdf?appointmentId=${appointment.id}" target="_blank" class="btn btn-primary">
                <i class="bi bi-printer me-1"></i> In đơn thuốc (PDF)
            </a>
        </c:if>
        <a href="${pageContext.request.contextPath}/doctor/schedule?date=${appointment.appointmentDate}" class="btn btn-outline-secondary">
            &larr; Danh sách khám
        </a>
    </div>
</div>

<c:if test="${not empty error}">
    <div class="alert alert-danger py-2 small"><c:out value="${error}"/></div>
</c:if>

<div class="card p-3 mb-3">
    <div class="row g-2 small">
        <div class="col-md-4">
            Họ tên bệnh nhân: <b class="text-dark"><c:out value="${appointment.patientName}"/></b> (${appointment.patientGenderLabel})
        </div>
        <div class="col-md-4">
            Ngày sinh: <b class="text-dark">${appointment.patientDob != null ? appointment.patientDob : 'Chưa khai'}</b>
            · ĐT: <b class="text-dark"><c:out value="${appointment.patientPhone}"/></b>
        </div>
        <div class="col-md-4">
            Dịch vụ đăng ký: <b class="text-dark"><c:out value="${not empty appointment.serviceName ? appointment.serviceName : 'Khám lâm sàng'}"/></b>
        </div>
        <div class="col-12">
            Triệu chứng ban đầu: <span class="text-dark"><c:out value="${appointment.symptoms}"/></span>
        </div>
    </div>

    <div class="medical-alert-box mt-2">
        <b>Tiền sử bệnh lý / Dị ứng thuốc:</b>
        <c:choose>
            <c:when test="${not empty appointment.patientMedicalHistory}">
                <span class="fw-semibold"><c:out value="${appointment.patientMedicalHistory}"/></span>
            </c:when>
            <c:otherwise>Chưa ghi nhận tiền sử dị ứng trên hồ sơ.</c:otherwise>
        </c:choose>
    </div>
</div>

<c:choose>
    <c:when test="${readOnlyMode && existingRecord != null}">
        <div class="card p-4">
            <div class="mb-3">
                <div class="small text-muted">Chẩn đoán xác định</div>
                <div class="fw-bold fs-6"><c:out value="${existingRecord.diagnosis}"/></div>
            </div>
            <div class="row g-3 mb-3 small">
                <div class="col-md-8">
                    <span class="text-muted d-block">Hướng dẫn điều trị & lời dặn:</span>
                    <div><c:out value="${not empty existingRecord.doctorNotes ? existingRecord.doctorNotes : 'Không có ghi chú thêm'}"/></div>
                </div>
                <div class="col-md-4">
                    <span class="text-muted d-block">Hẹn tái khám:</span>
                    <div class="fw-semibold">${existingRecord.reExamDate != null ? existingRecord.reExamDate : 'Không hẹn tái khám'}</div>
                </div>
            </div>

            <h2 class="h6 fw-bold mb-2">Đơn thuốc đã kê</h2>
            <c:choose>
                <c:when test="${empty existingRecord.items}">
                    <div class="small text-muted">Ca khám không chỉ định thuốc.</div>
                </c:when>
                <c:otherwise>
                    <div class="table-responsive border rounded mb-3">
                        <table class="table table-sm">
                            <thead>
                                <tr>
                                    <th>Mã</th>
                                    <th>Tên thuốc</th>
                                    <th>ĐVT</th>
                                    <th class="text-center">SL</th>
                                    <th>Cách dùng</th>
                                    <th class="text-end">Thành tiền</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="it" items="${existingRecord.items}">
                                    <tr>
                                        <td><code><c:out value="${it.medicineCode}"/></code></td>
                                        <td class="fw-semibold"><c:out value="${it.medicineName}"/></td>
                                        <td><c:out value="${it.unit}"/></td>
                                        <td class="text-center num">${it.quantity}</td>
                                        <td class="small"><c:out value="${it.dosage}"/></td>
                                        <td class="text-end price-text"><fmt:formatNumber value="${it.lineTotal}" type="number"/> đ</td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:otherwise>
            </c:choose>

            <c:if test="${invoice != null}">
                <div class="d-flex flex-wrap justify-content-end gap-4 pt-2 border-top small">
                    <span>Công khám: <b class="price-text"><fmt:formatNumber value="${invoice.consultationFee}" type="number"/> đ</b></span>
                    <span>Dịch vụ: <b class="price-text"><fmt:formatNumber value="${invoice.serviceFee}" type="number"/> đ</b></span>
                    <span>Tiền thuốc: <b class="price-text"><fmt:formatNumber value="${invoice.medicineFee}" type="number"/> đ</b></span>
                    <span>Tổng viện phí: <b class="price-text text-primary"><fmt:formatNumber value="${invoice.totalAmount}" type="number"/> đ</b></span>
                </div>
            </c:if>
        </div>
    </c:when>

    <c:otherwise>
        <form action="${pageContext.request.contextPath}/doctor/exam" method="post" class="card p-4" id="examForm">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
            <input type="hidden" name="appointmentId" value="${appointment.id}">

            <div class="mb-3">
                <label class="form-label" for="diagnosis">Chẩn đoán lâm sàng *</label>
                <textarea name="diagnosis" id="diagnosis" rows="2" class="form-control" required
                          placeholder="Nhập chẩn đoán bệnh chính và bệnh kèm theo (nếu có)..."><c:out value="${draftDiagnosis}"/></textarea>
            </div>

            <div class="row g-3 mb-3">
                <div class="col-md-8">
                    <label class="form-label" for="doctorNotes">Lời dặn điều trị & chế độ sinh hoạt</label>
                    <input type="text" name="doctorNotes" id="doctorNotes" value="<c:out value='${draftNotes}'/>"
                           class="form-control" placeholder="Ví dụ: Nghỉ ngơi, uống đủ nước, tái khám nếu sốt cao...">
                </div>
                <div class="col-md-4">
                    <label class="form-label" for="reExamDate">Ngày hẹn tái khám (nếu cần)</label>
                    <input type="date" name="reExamDate" id="reExamDate" min="${minReExamDate}"
                           value="<c:out value='${draftReExamDate}'/>" class="form-control">
                </div>
            </div>

            <div class="d-flex justify-content-between align-items-center mt-2 mb-2">
                <span class="fw-bold" style="color:#143247;">Chỉ định đơn thuốc</span>
                <button type="button" class="btn btn-sm btn-outline-primary" onclick="addMedicineRow()">+ Thêm thuốc</button>
            </div>

            <div class="table-responsive border rounded mb-3">
                <table class="table table-sm" id="medTable">
                    <thead>
                        <tr>
                            <th style="width: 38%;">Tên thuốc (Tồn kho · Đơn giá)</th>
                            <th style="width: 12%;">Số lượng</th>
                            <th>Liều dùng & Cách uống</th>
                            <th style="width: 15%;" class="text-end">Thành tiền</th>
                            <th style="width: 50px;"></th>
                        </tr>
                    </thead>
                    <tbody id="medBody">
                        <tr class="med-row">
                            <td>
                                <select name="medicineId" class="form-select form-select-sm med-select" onchange="recalcBill()">
                                    <option value="" data-price="0">-- Chọn thuốc (hoặc để trống nếu không kê) --</option>
                                    <c:forEach var="m" items="${medicines}">
                                        <option value="${m.id}" data-price="${m.unitPrice}" data-stock="${m.stockQuantity}">
                                            <c:out value="${m.name}"/> (Còn ${m.stockQuantity} <c:out value="${m.unit}"/> · <fmt:formatNumber value="${m.unitPrice}" type="number"/>đ)
                                        </option>
                                    </c:forEach>
                                </select>
                            </td>
                            <td>
                                <input type="number" name="quantity" class="form-control form-control-sm med-qty"
                                       min="1" max="10000" value="10" oninput="recalcBill()">
                            </td>
                            <td>
                                <input type="text" name="dosage" class="form-control form-control-sm"
                                       placeholder="Ví dụ: Sáng 1 viên, tối 1 viên sau ăn">
                            </td>
                            <td class="text-end price-text small fw-semibold med-line-total">0 đ</td>
                            <td class="text-center">
                                <button type="button" class="btn btn-sm btn-outline-secondary py-0 px-2"
                                        onclick="removeMedRow(this)" title="Xóa dòng">&times;</button>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>

            <div class="d-flex flex-wrap justify-content-between align-items-center p-3 rounded border bg-light gap-3">
                <div class="small">
                    Công khám: <b class="price-text"><fmt:formatNumber value="${appointment.consultationFee}" type="number"/> đ</b>
                    · Dịch vụ: <b class="price-text"><fmt:formatNumber value="${appointment.serviceFee}" type="number"/> đ</b>
                    · Tiền thuốc: <b class="price-text" id="medSubtotalText">0 đ</b>
                    <span class="mx-2">|</span>
                    Tổng dự kiến thu ngân: <b class="price-text text-primary fs-6" id="grandTotalText">0 đ</b>
                </div>
                <button type="submit" class="btn btn-primary px-4">
                    Lưu bệnh án & Hoàn tất ca khám
                </button>
            </div>
        </form>

        <script>
            const baseConsult = Number(${appointment.consultationFee});
            const baseService = Number(${appointment.serviceFee});
            const rowHtml = document.querySelector('#medBody tr').outerHTML;

            function fmtMoney(v) {
                return Number(v || 0).toLocaleString('vi-VN') + ' đ';
            }

            function addMedicineRow() {
                document.getElementById('medBody').insertAdjacentHTML('beforeend', rowHtml);
                recalcBill();
            }

            function removeMedRow(btn) {
                const rows = document.querySelectorAll('#medBody tr');
                if (rows.length > 1) {
                    btn.closest('tr').remove();
                } else {
                    rows[0].querySelector('.med-select').value = '';
                }
                recalcBill();
            }

            function recalcBill() {
                let medTotal = 0;
                document.querySelectorAll('#medBody tr').forEach(tr => {
                    const sel = tr.querySelector('.med-select');
                    const qtyInput = tr.querySelector('.med-qty');
                    const opt = sel.selectedOptions[0];
                    const price = (opt && sel.value) ? Number(opt.dataset.price || 0) : 0;
                    const qty = Math.max(0, Number(qtyInput.value || 0));
                    const line = price * qty;
                    tr.querySelector('.med-line-total').textContent = fmtMoney(line);
                    medTotal += line;
                });
                document.getElementById('medSubtotalText').textContent = fmtMoney(medTotal);
                document.getElementById('grandTotalText').textContent = fmtMoney(baseConsult + baseService + medTotal);
            }

            recalcBill();
        </script>
    </c:otherwise>
</c:choose>

<jsp:include page="/views/common/footer.jsp"/>
