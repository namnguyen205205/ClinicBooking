<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="currentRole" value="${sessionScope.currentUser != null ? sessionScope.currentUser.role : ''}"/>
</main>
<footer class="footer-clinic py-3 mt-4 no-print">
    <div class="container">
        <c:choose>
            <c:when test="${currentRole == 'ADMIN' || currentRole == 'DOCTOR'}">
                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 small">
                    <span>Hệ thống quản lý nghiệp vụ nội bộ · Phòng khám Đa khoa Minh Tâm</span>
                    <span>Hỗ trợ kỹ thuật nội bộ: Phòng CNTT (Nhóm 5)</span>
                </div>
            </c:when>
            <c:otherwise>
                <div class="row g-3 py-2">
                    <div class="col-md-6">
                        <div class="fw-semibold text-dark mb-1">Phòng khám Đa khoa Minh Tâm</div>
                        <div>Địa chỉ: 128 Nguyễn Thị Minh Khai, Phường Võ Thị Sáu, Quận 3, TP.HCM</div>
                        <div>Điện thoại: (028) 3822 6868 · Giờ nhận bệnh: 07:30 – 16:30 (Thứ 2 – Thứ 7)</div>
                    </div>
                    <div class="col-md-6 text-md-end d-flex flex-column justify-content-center">
                        <div>Vui lòng đến quầy tiếp đón trước giờ hẹn 10 – 15 phút để nhận số thứ tự vào phòng khám.</div>
                        <div class="mt-1 text-muted">&copy; 2026 Phòng khám Minh Tâm · Đồ án Phát triển ứng dụng Java (Nhóm 5)</div>
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</footer>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
