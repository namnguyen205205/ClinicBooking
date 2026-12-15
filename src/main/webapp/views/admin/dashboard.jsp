<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Dashboard Quản trị - ClinicCare"/></jsp:include>

<div class="d-flex flex-wrap justify-content-between align-items-center mb-4 gap-2">
    <div>
        <h3 class="section-title mb-1">Dashboard Thống kê Phòng khám</h3>
        <p class="text-muted small mb-0">Tổng quan hoạt động khám chữa bệnh và doanh thu</p>
    </div>
    <div class="d-flex gap-2">
        <a href="${pageContext.request.contextPath}/admin/checkin" class="btn btn-primary">
            <i class="bi bi-qr-code-scan me-1"></i> Check-in QR
        </a>
        <a href="${pageContext.request.contextPath}/admin/export-excel" class="btn btn-success">
            <i class="bi bi-file-earmark-excel me-1"></i> Xuất báo cáo Excel
        </a>
    </div>
</div>

<div class="row g-3 mb-4">
    <div class="col-md-6 col-lg-3">
        <div class="card kpi-card p-3">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <div class="text-muted small fw-semibold">Tổng Doanh thu (Đã thu)</div>
                    <div class="fs-4 fw-bold text-primary mt-1"><fmt:formatNumber value="${summary.totalRevenue}" type="number"/> đ</div>
                </div>
                <div class="kpi-icon bg-primary-subtle"><i class="bi bi-cash-stack"></i></div>
            </div>
        </div>
    </div>
    <div class="col-md-6 col-lg-3">
        <div class="card kpi-card p-3" style="border-top-color: #0284c7;">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <div class="text-muted small fw-semibold">Tổng Lịch hẹn</div>
                    <div class="fs-4 fw-bold mt-1" style="color: #0284c7;">${summary.totalAppointments}</div>
                </div>
                <div class="kpi-icon bg-info-subtle"><i class="bi bi-calendar2-check"></i></div>
            </div>
        </div>
    </div>
    <div class="col-md-6 col-lg-3">
        <div class="card kpi-card p-3" style="border-top-color: #059669;">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <div class="text-muted small fw-semibold">Ca khám hoàn thành</div>
                    <div class="fs-4 fw-bold mt-1" style="color: #059669;">${summary.completedAppointments}</div>
                </div>
                <div class="kpi-icon" style="background:#ecfdf5; color:#059669;"><i class="bi bi-check2-circle"></i></div>
            </div>
        </div>
    </div>
    <div class="col-md-6 col-lg-3">
        <div class="card kpi-card p-3" style="border-top-color: #6366f1;">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <div class="text-muted small fw-semibold">Nhân sự / Bệnh nhân</div>
                    <div class="fs-4 fw-bold text-dark mt-1">${summary.totalDoctors} BS • ${summary.totalPatients} BN</div>
                </div>
                <div class="kpi-icon" style="background:#eef2ff; color:#4f46e5;"><i class="bi bi-people"></i></div>
            </div>
        </div>
    </div>
</div>

<div class="row g-4">
    <div class="col-lg-7">
        <div class="card p-4 h-100">
            <h5 class="fw-bold mb-3">Doanh thu theo Chuyên khoa (VNĐ)</h5>
            <canvas id="revenueChart" height="140"></canvas>
        </div>
    </div>
    <div class="col-lg-5">
        <div class="card p-4 h-100">
            <h5 class="fw-bold mb-3">Tỷ lệ Trạng thái Lịch hẹn</h5>
            <canvas id="statusChart" height="140"></canvas>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.3/dist/chart.umd.min.js"></script>
<script>
    const specLabels = ${specLabelsJson};
    const specValues = ${specValuesJson};
    const statusLabels = ${statusLabelsJson};
    const statusValues = ${statusValuesJson};

    new Chart(document.getElementById('revenueChart'), {
        type: 'bar',
        data: {
            labels: specLabels,
            datasets: [{
                label: 'Doanh thu (VNĐ)',
                data: specValues,
                backgroundColor: '#0f766e',
                hoverBackgroundColor: '#14b8a6',
                borderRadius: 8
            }]
        },
        options: {
            responsive: true,
            plugins: { legend: { display: false } },
            scales: { y: { grid: { color: '#f1f5f9' } }, x: { grid: { display: false } } }
        }
    });

    new Chart(document.getElementById('statusChart'), {
        type: 'doughnut',
        data: {
            labels: statusLabels,
            datasets: [{
                data: statusValues,
                backgroundColor: ['#059669', '#0f766e', '#0284c7', '#f59e0b', '#e11d48'],
                borderWidth: 0
            }]
        },
        options: { responsive: true, cutout: '65%' }
    });
</script>

<jsp:include page="/views/common/footer.jsp"/>
