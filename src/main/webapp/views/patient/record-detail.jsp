<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Chi tiết Bệnh án & Đơn thuốc"/></jsp:include>

<div class="d-flex justify-content-between align-items-center mb-3">
    <h3 class="fw-bold text-primary mb-0"><i class="bi bi-file-earmark-medical"></i> Kết quả khám & Đơn thuốc</h3>
    <div class="d-flex gap-2">
        <c:if test="${record != null}">
            <a href="${pageContext.request.contextPath}/prescription-pdf?appointmentId=${appointment.id}" target="_blank" class="btn btn-danger">
                <i class="bi bi-file-earmark-pdf"></i> Xuất Đơn thuốc PDF
            </a>
        </c:if>
        <a href="${pageContext.request.contextPath}/patient/appointments" class="btn btn-outline-secondary">← Quay lại</a>
    </div>
</div>

<div class="card shadow-sm p-4">
    <div class="row mb-3">
        <div class="col-md-6">
            <div><b>Mã lịch hẹn:</b> ${appointment.bookingCode}</div>
            <div><b>Bệnh nhân:</b> <c:out value="${appointment.patientName}"/></div>
            <div><b>Triệu chứng:</b> <c:out value="${appointment.symptoms}"/></div>
        </div>
        <div class="col-md-6">
            <div><b>Bác sĩ khám:</b> <c:out value="${appointment.doctorName}"/> (${appointment.specialtyName})</div>
            <div><b>Ngày khám:</b> ${appointment.appointmentDate} (${appointment.slotLabel})</div>
        </div>
    </div>
    <hr>
    <c:choose>
        <c:when test="${record == null}">
            <div class="alert alert-info mb-0">Bác sĩ chưa cập nhật kết quả khám cho lịch hẹn này.</div>
        </c:when>
        <c:otherwise>
            <div class="mb-2"><b>Chẩn đoán:</b> <span class="text-danger fw-semibold"><c:out value="${record.diagnosis}"/></span></div>
            <div class="mb-2"><b>Lời dặn của bác sĩ:</b> <c:out value="${record.doctorNotes}"/></div>
            <c:if test="${record.reExamDate != null}">
                <div class="mb-3"><b>Ngày hẹn tái khám:</b> <span class="badge bg-warning text-dark">${record.reExamDate}</span></div>
            </c:if>

            <h5 class="fw-bold mt-3 mb-2">Đơn thuốc</h5>
            <table class="table table-bordered align-middle">
                <thead class="table-light">
                    <tr>
                        <th>Tên thuốc</th>
                        <th>ĐVT</th>
                        <th>SL</th>
                        <th>Liều dùng</th>
                        <th class="text-end">Thành tiền</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="it" items="${record.items}">
                        <tr>
                            <td class="fw-semibold"><c:out value="${it.medicineName}"/></td>
                            <td>${it.unit}</td>
                            <td>${it.quantity}</td>
                            <td><c:out value="${it.dosage}"/></td>
                            <td class="text-end"><fmt:formatNumber value="${it.lineTotal}" type="number"/> đ</td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </c:otherwise>
    </c:choose>
</div>

<jsp:include page="/views/common/footer.jsp"/>
