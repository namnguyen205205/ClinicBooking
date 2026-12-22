<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Tổng quan hoạt động · Phòng khám Minh Tâm"/></jsp:include>

<div class="page-header">
    <div>
        <h1 class="page-title">Tổng quan hoạt động phòng khám</h1>
        <p class="page-subtitle">Số liệu tổng hợp lượt khám, trạng thái tiếp nhận và doanh thu thực thu tại quầy</p>
    </div>
    <div class="d-flex flex-wrap gap-2">
        <a href="${pageContext.request.contextPath}/admin/checkin" class="btn btn-primary">
            Mở Quầy tiếp đón
        </a>
        <a href="${pageContext.request.contextPath}/admin/export-excel" class="btn btn-outline-primary">
            <i class="bi bi-download me-1"></i> Xuất sổ doanh thu (.xlsx)
        </a>
    </div>
</div>

<div class="row g-3 mb-4">
    <div class="col-sm-6 col-lg-3">
        <div class="stat-strip-item">
            <div class="stat-label">Doanh thu đã quyết toán</div>
            <div class="stat-value" style="color:#18794e;"><fmt:formatNumber value="${summary.totalRevenue}" type="number"/> đ</div>
        </div>
    </div>
    <div class="col-sm-6 col-lg-3">
        <div class="stat-strip-item">
            <div class="stat-label">Tổng số phiếu đặt hẹn</div>
            <div class="stat-value">${summary.totalAppointments}</div>
        </div>
    </div>
    <div class="col-sm-6 col-lg-3">
        <div class="stat-strip-item">
            <div class="stat-label">Số ca đã khám hoàn tất</div>
            <div class="stat-value">${summary.completedAppointments}</div>
        </div>
    </div>
    <div class="col-sm-6 col-lg-3">
        <div class="stat-strip-item">
            <div class="stat-label">Quy mô nhân sự & bệnh nhân</div>
            <div class="stat-value">${summary.totalDoctors} BS · ${summary.totalPatients} BN</div>
        </div>
    </div>
</div>

<div class="row g-4">
    <div class="col-lg-7">
        <div class="card p-3 h-100">
            <div class="fw-semibold mb-3" style="color:#143247;">Doanh thu đã thu theo Chuyên khoa (VNĐ)</div>
            <canvas id="revenueChart" height="145"></canvas>
        </div>
    </div>
    <div class="col-lg-5">
        <div class="card p-3 h-100">
            <div class="fw-semibold mb-3" style="color:#143247;">Cơ cấu trạng thái phiếu hẹn</div>
            <canvas id="statusChart" height="145"></canvas>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.3/dist/chart.umd.min.js"></script>
<script>
    const specLabels = ${specLabelsJson};
    const specValues = ${specValuesJson};
    const rawStatusLabels = ${statusLabelsJson};
    const statusValues = ${statusValuesJson};

    const statusViMap = {
        'PENDING': 'Chờ xác nhận',
        'CONFIRMED': 'Đã đặt hẹn',
        'CHECKED_IN': 'Chờ vào khám',
        'COMPLETED': 'Đã khám xong',
        'CANCELLED': 'Đã hủy'
    };
    const statusLabels = rawStatusLabels.map(k => statusViMap[k] || k);

    new Chart(document.getElementById('revenueChart'), {
        type: 'bar',
        data: {
            labels: specLabels,
            datasets: [{
                label: 'Doanh thu (VNĐ)',
                data: specValues,
                backgroundColor: '#1a5678',
                borderRadius: 4,
                maxBarThickness: 48
            }]
        },
        options: {
            responsive: true,
            plugins: { legend: { display: false } },
            scales: {
                y: { grid: { color: '#edf2f7' }, ticks: { callback: v => v.toLocaleString('vi-VN') } },
                x: { grid: { display: false } }
            }
        }
    });

    new Chart(document.getElementById('statusChart'), {
        type: 'doughnut',
        data: {
            labels: statusLabels,
            datasets: [{
                data: statusValues,
                backgroundColor: ['#18794e', '#1a5678', '#d97706', '#3b82f6', '#94a3b8'],
                borderWidth: 1,
                borderColor: '#ffffff'
            }]
        },
        options: {
            responsive: true,
            cutout: '62%',
            plugins: { legend: { position: 'bottom' } }
        }
    });
</script>

<jsp:include page="/views/common/footer.jsp"/>
