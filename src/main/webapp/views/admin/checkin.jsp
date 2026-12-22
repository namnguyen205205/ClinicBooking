<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Quầy tiếp đón · Phòng khám Minh Tâm"/></jsp:include>

<div class="page-header no-print">
    <div>
        <h1 class="page-title">Quầy tiếp đón & Cấp số thứ tự phòng khám</h1>
        <p class="page-subtitle">Ngày làm việc hôm nay: <b>${todayStr}</b> · Quét mã phiếu hẹn hoặc tìm theo tên, số điện thoại bệnh nhân</p>
    </div>
</div>

<div class="row g-4">
    <div class="col-lg-4">
        <div class="card p-3 mb-3 no-print">
            <h2 class="h6 fw-bold mb-2">Tiếp nhận nhanh bằng Mã phiếu</h2>
            <c:if test="${not empty error}">
                <div class="alert alert-danger py-2 small"><c:out value="${error}"/></div>
            </c:if>
            <c:if test="${not empty success}">
                <div class="alert alert-success py-2 small"><c:out value="${success}"/></div>
            </c:if>

            <form action="${pageContext.request.contextPath}/admin/checkin" method="post">
                <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                <div class="mb-2">
                    <label class="form-label" for="bookingCodeInput">Mã phiếu hẹn (quét QR hoặc gõ mã)</label>
                    <input type="text" id="bookingCodeInput" name="bookingCode" class="form-control text-uppercase num"
                           placeholder="Ví dụ: CLN20260004 hoặc PK..." autofocus required>
                </div>
                <button type="submit" class="btn btn-primary w-100">Tiếp nhận & Cấp số thứ tự</button>
            </form>
        </div>

        <c:if test="${checkedAppt != null}">
            <div class="queue-ticket text-center">
                <div class="small fw-semibold text-muted">PHÒNG KHÁM ĐA KHOA MINH TÂM</div>
                <div class="small text-muted mb-2">PHIẾU SỐ THỨ TỰ KHÁM BỆNH</div>
                <div class="display-5 fw-bold num my-1" style="color:#143247;">#${checkedAppt.queueNumber}</div>
                <div class="fw-bold"><c:out value="${checkedAppt.patientName}"/></div>
                <div class="small mt-1">
                    Phòng khám: <b><c:out value="${checkedAppt.roomNumber}"/></b> · <c:out value="${checkedAppt.doctorName}"/>
                </div>
                <div class="small text-muted">
                    Mã phiếu: <c:out value="${checkedAppt.bookingCode}"/> · Khung giờ: <c:out value="${checkedAppt.slotLabel}"/>
                </div>
                <button type="button" class="btn btn-sm btn-outline-secondary mt-3 no-print" onclick="window.print()">
                    <i class="bi bi-printer me-1"></i> In phiếu số thứ tự
                </button>
            </div>
        </c:if>
    </div>

    <div class="col-lg-8 no-print">
        <div class="card mb-4">
            <div class="card-header d-flex flex-wrap justify-content-between align-items-center gap-2">
                <span>Khách hẹn hôm nay chờ đến quầy (${waitingArrivalList.size()})</span>
                <form action="${pageContext.request.contextPath}/admin/checkin" method="get" class="d-flex gap-1">
                    <input type="text" name="q" value="<c:out value='${q}'/>" class="form-control form-control-sm"
                           placeholder="Tìm tên, SĐT, mã phiếu..." style="width: 210px;">
                    <button type="submit" class="btn btn-sm btn-outline-primary">Tìm</button>
                    <c:if test="${not empty q}">
                        <a href="${pageContext.request.contextPath}/admin/checkin" class="btn btn-sm btn-outline-secondary">Xóa</a>
                    </c:if>
                </form>
            </div>
            <div class="table-responsive">
                <table class="table table-hover">
                    <thead>
                        <tr>
                            <th>Giờ hẹn</th>
                            <th>Mã phiếu</th>
                            <th>Người khám & SĐT</th>
                            <th>Bác sĩ / Phòng</th>
                            <th class="text-end">Tiếp nhận</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:if test="${empty waitingArrivalList}">
                            <tr><td colspan="5" class="text-center py-3 text-muted small">Không có khách hẹn chờ tiếp nhận phù hợp.</td></tr>
                        </c:if>
                        <c:forEach var="a" items="${waitingArrivalList}">
                            <tr>
                                <td class="num fw-semibold text-primary"><c:out value="${a.slotLabel}"/></td>
                                <td class="num"><b><c:out value="${a.bookingCode}"/></b></td>
                                <td>
                                    <div class="fw-semibold"><c:out value="${a.patientName}"/></div>
                                    <div class="small text-muted"><c:out value="${a.patientPhone}"/></div>
                                </td>
                                <td class="small">
                                    <div><c:out value="${a.doctorName}"/></div>
                                    <div class="text-muted">Phòng <b><c:out value="${a.roomNumber}"/></b></div>
                                </td>
                                <td class="text-end">
                                    <form action="${pageContext.request.contextPath}/admin/checkin" method="post" class="d-inline">
                                        <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
                                        <input type="hidden" name="bookingCode" value="${a.bookingCode}">
                                        <button type="submit" class="btn btn-sm btn-primary">Cấp số</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>

        <div class="card">
            <div class="card-header">Hàng đợi đã cấp số hôm nay đang chờ bác sĩ gọi (${todayList.size()})</div>
            <div class="table-responsive">
                <table class="table table-hover">
                    <thead>
                        <tr>
                            <th>Phòng / STT</th>
                            <th>Mã phiếu</th>
                            <th>Bệnh nhân</th>
                            <th>Bác sĩ phụ trách</th>
                            <th>Giờ hẹn</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:if test="${empty todayList}">
                            <tr><td colspan="5" class="text-center py-3 text-muted small">Hiện chưa có bệnh nhân nào trong hàng đợi chờ khám.</td></tr>
                        </c:if>
                        <c:forEach var="a" items="${todayList}">
                            <tr>
                                <td class="num">
                                    <span class="fw-bold"><c:out value="${a.roomNumber}"/></span>
                                    · <span class="badge bg-primary">STT #${a.queueNumber}</span>
                                </td>
                                <td class="num"><c:out value="${a.bookingCode}"/></td>
                                <td>
                                    <span class="fw-semibold"><c:out value="${a.patientName}"/></span>
                                    <span class="small text-muted d-block"><c:out value="${a.patientPhone}"/></span>
                                </td>
                                <td class="small"><c:out value="${a.doctorName}"/></td>
                                <td class="small num"><c:out value="${a.slotLabel}"/></td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<jsp:include page="/views/common/footer.jsp"/>
