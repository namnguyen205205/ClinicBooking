<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Phiếu kết quả khám · ${appointment.bookingCode}"/></jsp:include>

<div class="page-header">
    <div>
        <h1 class="page-title">Phiếu kết quả khám & Đơn thuốc</h1>
        <p class="page-subtitle">Mã hồ sơ: <b><c:out value="${appointment.bookingCode}"/></b> · Ngày khám: ${appointment.appointmentDate}</p>
    </div>
    <div class="d-flex gap-2">
        <c:if test="${record != null}">
            <a href="${pageContext.request.contextPath}/prescription-pdf?appointmentId=${appointment.id}" target="_blank" class="btn btn-primary">
                <i class="bi bi-printer me-1"></i> Tải / In đơn thuốc (PDF)
            </a>
        </c:if>
        <a href="${pageContext.request.contextPath}/patient/appointments" class="btn btn-outline-secondary">&larr; Danh sách phiếu hẹn</a>
    </div>
</div>

<div class="row g-4">
    <div class="col-lg-8">
        <div class="card p-4">
            <h2 class="h6 fw-bold border-bottom pb-2 mb-3" style="color:#143247;">1. Thông tin hành chính & Lâm sàng</h2>
            <div class="row g-2 small mb-3">
                <div class="col-sm-6">Họ tên người bệnh: <b class="text-dark"><c:out value="${appointment.patientName}"/></b> (${appointment.patientGenderLabel})</div>
                <div class="col-sm-6">Ngày sinh: <b class="text-dark">${appointment.patientDob != null ? appointment.patientDob : 'Chưa khai'}</b></div>
                <div class="col-sm-6">Bác sĩ khám: <b class="text-dark"><c:out value="${appointment.doctorName}"/></b></div>
                <div class="col-sm-6">Chuyên khoa / Phòng: <b class="text-dark"><c:out value="${appointment.specialtyName}"/> · <c:out value="${appointment.roomNumber}"/></b></div>
                <div class="col-12">Lý do khám ban đầu: <span class="text-dark"><c:out value="${appointment.symptoms}"/></span></div>
            </div>

            <c:choose>
                <c:when test="${record == null}">
                    <div class="alert alert-secondary small mb-0">Bác sĩ chưa hoàn tất hồ sơ khám cho phiếu hẹn này.</div>
                </c:when>
                <c:otherwise>
                    <div class="p-3 rounded border bg-light mb-3">
                        <div class="mb-2">
                            <span class="small text-muted d-block">Chẩn đoán của bác sĩ:</span>
                            <span class="fw-bold" style="color:#143247;"><c:out value="${record.diagnosis}"/></span>
                        </div>
                        <c:if test="${not empty record.doctorNotes}">
                            <div class="mb-2 small">
                                <span class="text-muted">Hướng dẫn điều trị & sinh hoạt:</span>
                                <div><c:out value="${record.doctorNotes}"/></div>
                            </div>
                        </c:if>
                        <c:if test="${record.reExamDate != null}">
                            <div class="small">
                                Lịch hẹn tái khám: <b class="text-primary">${record.reExamDate}</b>
                            </div>
                        </c:if>
                    </div>

                    <h2 class="h6 fw-bold mb-2" style="color:#143247;">2. Chỉ định thuốc điều trị</h2>
                    <c:choose>
                        <c:when test="${empty record.items}">
                            <div class="small text-muted">Không kê thuốc (chỉ theo dõi và thực hiện theo lời dặn bác sĩ).</div>
                        </c:when>
                        <c:otherwise>
                            <div class="table-responsive border rounded">
                                <table class="table table-sm">
                                    <thead>
                                        <tr>
                                            <th>Tên thuốc</th>
                                            <th>ĐVT</th>
                                            <th class="text-center">SL</th>
                                            <th>Liều dùng & Cách uống</th>
                                            <th class="text-end">Thành tiền</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="it" items="${record.items}">
                                            <tr>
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
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <div class="col-lg-4">
        <div class="card">
            <div class="card-header">Bảng kê chi phí khám chữa bệnh</div>
            <div class="card-body p-3">
                <c:choose>
                    <c:when test="${invoice == null}">
                        <div class="small text-muted">Bảng kê viện phí sẽ hiển thị sau khi bác sĩ hoàn tất ca khám.</div>
                    </c:when>
                    <c:otherwise>
                        <div class="summary-row">
                            <span class="text-muted">Công khám chuyên khoa</span>
                            <span class="price-text"><fmt:formatNumber value="${invoice.consultationFee}" type="number"/> đ</span>
                        </div>
                        <div class="summary-row">
                            <span class="text-muted">Dịch vụ cận lâm sàng</span>
                            <span class="price-text"><fmt:formatNumber value="${invoice.serviceFee}" type="number"/> đ</span>
                        </div>
                        <div class="summary-row">
                            <span class="text-muted">Tiền thuốc theo đơn</span>
                            <span class="price-text"><fmt:formatNumber value="${invoice.medicineFee}" type="number"/> đ</span>
                        </div>
                        <div class="d-flex justify-content-between align-items-center pt-2 mt-2 border-top">
                            <span class="fw-semibold">Tổng thanh toán</span>
                            <span class="fw-bold fs-5 price-text" style="color:#143247;">
                                <fmt:formatNumber value="${invoice.totalAmount}" type="number"/> đ
                            </span>
                        </div>
                        <div class="mt-3 pt-2 border-top d-flex justify-content-between align-items-center small">
                            <span class="text-muted">Trạng thái thu ngân:</span>
                            <c:choose>
                                <c:when test="${invoice.paymentStatus == 'PAID'}">
                                    <span class="status-badge status-completed">Đã thanh toán (${invoice.paymentMethod})</span>
                                </c:when>
                                <c:otherwise>
                                    <span class="status-badge status-pending">Chờ thanh toán tại quầy</span>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
