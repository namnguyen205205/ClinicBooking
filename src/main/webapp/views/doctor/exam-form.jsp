<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Khám bệnh & Kê đơn"/></jsp:include>

<div class="d-flex justify-content-between align-items-center mb-3">
    <h3 class="fw-bold text-primary mb-0"><i class="bi bi-prescription2"></i> Phiếu khám & Kê đơn thuốc</h3>
    <a href="${pageContext.request.contextPath}/doctor/schedule?all=1" class="btn btn-outline-secondary">← Quay lại lịch khám</a>
</div>

<c:if test="${not empty error}">
    <div class="alert alert-danger"><c:out value="${error}"/></div>
</c:if>

<div class="card shadow-sm p-4 mb-4">
    <div class="row">
        <div class="col-md-6">
            <div><b>Mã lịch hẹn:</b> ${appointment.bookingCode}</div>
            <div><b>Bệnh nhân:</b> <c:out value="${appointment.patientName}"/> (${appointment.patientPhone})</div>
            <div><b>Triệu chứng ban đầu:</b> <c:out value="${appointment.symptoms}"/></div>
        </div>
        <div class="col-md-6">
            <div><b>Phí khám:</b> <fmt:formatNumber value="${appointment.consultationFee}" type="number"/> đ</div>
            <div><b>Dịch vụ kèm theo:</b> ${appointment.serviceName != null ? appointment.serviceName : 'Không'}
                (<fmt:formatNumber value="${appointment.serviceFee}" type="number"/> đ)</div>
        </div>
    </div>
</div>

<form action="${pageContext.request.contextPath}/doctor/exam" method="post" class="card shadow-sm p-4">
    <input type="hidden" name="appointmentId" value="${appointment.id}">

    <div class="mb-3">
        <label class="form-label fw-semibold">Chẩn đoán bệnh *</label>
        <textarea name="diagnosis" rows="2" class="form-control" required placeholder="VD: Viêm họng cấp, sốt siêu vi..."></textarea>
    </div>

    <div class="row g-3 mb-3">
        <div class="col-md-8">
            <label class="form-label fw-semibold">Lời dặn của bác sĩ</label>
            <input type="text" name="doctorNotes" class="form-control" placeholder="VD: Uống nhiều nước ấm, kiêng đồ lạnh...">
        </div>
        <div class="col-md-4">
            <label class="form-label fw-semibold">Ngày hẹn tái khám (tùy chọn)</label>
            <input type="date" name="reExamDate" class="form-control">
        </div>
    </div>

    <div class="d-flex justify-content-between align-items-center mt-3 mb-2">
        <h5 class="fw-bold text-primary mb-0">Kê đơn từ Kho thuốc (Tự tính tiền & trừ tồn kho)</h5>
        <button type="button" class="btn btn-sm btn-outline-primary" onclick="addMedicineRow()">+ Thêm dòng thuốc</button>
    </div>

    <div class="table-responsive mb-3">
        <table class="table table-bordered align-middle" id="medTable">
            <thead class="table-light">
                <tr>
                    <th style="width: 38%;">Thuốc (Tồn kho & Đơn giá)</th>
                    <th style="width: 14%;">Số lượng</th>
                    <th>Cách dùng / Liều lượng</th>
                    <th style="width: 70px;">Xóa</th>
                </tr>
            </thead>
            <tbody id="medBody">
                <tr>
                    <td>
                        <select name="medicineId" class="form-select">
                            <option value="">-- Không kê thuốc --</option>
                            <c:forEach var="m" items="${medicines}">
                                <option value="${m.id}">
                                    <c:out value="${m.name}"/> (Tồn: ${m.stockQuantity} ${m.unit} - <fmt:formatNumber value="${m.unitPrice}" type="number"/>đ)
                                </option>
                            </c:forEach>
                        </select>
                    </td>
                    <td><input type="number" name="quantity" class="form-control" min="1" value="10"></td>
                    <td><input type="text" name="dosage" class="form-control" placeholder="Sáng 1 viên, tối 1 viên sau ăn"></td>
                    <td class="text-center">
                        <button type="button" class="btn btn-sm btn-outline-danger" onclick="this.closest('tr').remove()">×</button>
                    </td>
                </tr>
            </tbody>
        </table>
    </div>

    <button type="submit" class="btn btn-success btn-lg w-100 fw-semibold">
        <i class="bi bi-check2-circle"></i> Hoàn tất ca khám, Trừ kho thuốc & Sinh hóa đơn
    </button>
</form>

<script>
    const rowTemplate = document.querySelector('#medBody tr').outerHTML;
    function addMedicineRow() {
        document.getElementById('medBody').insertAdjacentHTML('beforeend', rowTemplate);
    }
</script>

<jsp:include page="/views/common/footer.jsp"/>
