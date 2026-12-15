<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Đặt lịch khám - ClinicCare"/></jsp:include>

<div class="row justify-content-center">
    <div class="col-lg-8">
        <div class="card shadow-sm">
            <div class="card-body p-4">
                <h3 class="fw-bold text-primary mb-3"><i class="bi bi-calendar2-plus"></i> Đặt lịch khám bệnh trực tuyến</h3>
                <c:if test="${not empty error}">
                    <div class="alert alert-danger"><c:out value="${error}"/></div>
                </c:if>

                <form action="${pageContext.request.contextPath}/patient/booking" method="post" id="bookingForm">
                    <div class="mb-3">
                        <div class="d-flex justify-content-between">
                            <label class="form-label fw-semibold">1. Chọn hồ sơ người khám</label>
                            <a href="${pageContext.request.contextPath}/patient/profiles" class="small">+ Thêm hồ sơ người thân</a>
                        </div>
                        <select name="profileId" class="form-select" required>
                            <c:forEach var="p" items="${profiles}">
                                <option value="${p.id}">
                                    <c:out value="${p.fullName}"/> (${p.relationshipLabel} - ${p.phone})
                                </option>
                            </c:forEach>
                        </select>
                    </div>

                    <div class="row g-3 mb-3">
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">2. Chọn Bác sĩ</label>
                            <select name="doctorId" id="doctorId" class="form-select" required>
                                <option value="">-- Chọn bác sĩ --</option>
                                <c:forEach var="d" items="${doctors}">
                                    <option value="${d.id}" ${selectedDoctorId == d.id ? 'selected' : ''}>
                                        <c:out value="${d.fullName}"/> - <c:out value="${d.specialtyName}"/> (<fmt:formatNumber value="${d.consultationFee}" type="number"/>đ)
                                    </option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label fw-semibold">3. Chọn ngày khám</label>
                            <input type="date" name="appointmentDate" id="appointmentDate" class="form-control"
                                   min="${today}" value="${today}" required>
                        </div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-semibold">4. Chọn khung giờ còn trống <span class="badge bg-info text-dark">AJAX Real-time</span></label>
                        <input type="hidden" name="slotId" id="slotId" required>
                        <div id="slotsContainer" class="d-flex flex-wrap gap-2 p-3 bg-light rounded border">
                            <span class="text-muted small">Vui lòng chọn Bác sĩ và Ngày khám để tải khung giờ trống...</span>
                        </div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-semibold">5. Dịch vụ kỹ thuật đi kèm (tùy chọn)</label>
                        <select name="serviceId" class="form-select">
                            <option value="">-- Chỉ khám chuyên khoa --</option>
                            <c:forEach var="sv" items="${services}">
                                <option value="${sv.id}">
                                    <c:out value="${sv.name}"/> (<c:out value="${sv.specialtyName}"/> - <fmt:formatNumber value="${sv.price}" type="number"/>đ)
                                </option>
                            </c:forEach>
                        </select>
                    </div>

                    <div class="mb-4">
                        <label class="form-label fw-semibold">6. Triệu chứng / Lý do khám</label>
                        <textarea name="symptoms" rows="3" class="form-control" placeholder="Mô tả ngắn triệu chứng để bác sĩ nắm trước..." required></textarea>
                    </div>

                    <button type="submit" class="btn btn-primary btn-lg w-100 fw-semibold">
                        <i class="bi bi-check-circle"></i> Xác nhận đặt lịch & Nhận mã QR Check-in
                    </button>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
    const ctx = '${pageContext.request.contextPath}';
    const doctorSelect = document.getElementById('doctorId');
    const dateInput = document.getElementById('appointmentDate');
    const slotsContainer = document.getElementById('slotsContainer');
    const slotInput = document.getElementById('slotId');

    async function loadSlots() {
        const doctorId = doctorSelect.value;
        const date = dateInput.value;
        slotInput.value = '';

        if (!doctorId || !date) {
            slotsContainer.innerHTML = '<span class="text-muted small">Vui lòng chọn Bác sĩ và Ngày khám để tải khung giờ trống...</span>';
            return;
        }
        slotsContainer.innerHTML = '<span class="text-primary small">Đang tải khung giờ trống...</span>';
        try {
            const res = await fetch(ctx + '/api/available-slots?doctorId=' + encodeURIComponent(doctorId) + '&date=' + encodeURIComponent(date));
            const slots = await res.json();
            if (!slots.length) {
                slotsContainer.innerHTML = '<span class="text-danger small">Không có khung giờ khả dụng.</span>';
                return;
            }
            slotsContainer.innerHTML = '';
            slots.forEach(s => {
                const btn = document.createElement('button');
                btn.type = 'button';
                btn.className = 'btn btn-sm slot-btn ' + (s.booked ? 'btn-secondary disabled' : 'btn-outline-primary');
                btn.textContent = s.label + (s.booked ? ' (Kín)' : '');
                btn.disabled = s.booked;
                if (!s.booked) {
                    btn.onclick = () => {
                        document.querySelectorAll('.slot-btn').forEach(b => b.classList.remove('active-slot'));
                        btn.classList.add('active-slot');
                        slotInput.value = s.id;
                    };
                }
                slotsContainer.appendChild(btn);
            });
        } catch (err) {
            slotsContainer.innerHTML = '<span class="text-danger small">Lỗi tải khung giờ, vui lòng thử lại.</span>';
        }
    }

    doctorSelect.addEventListener('change', loadSlots);
    dateInput.addEventListener('change', loadSlots);
    document.getElementById('bookingForm').addEventListener('submit', e => {
        if (!slotInput.value) {
            e.preventDefault();
            alert('Vui lòng chọn 1 khung giờ còn trống!');
        }
    });
    if (doctorSelect.value) loadSlots();
</script>

<jsp:include page="/views/common/footer.jsp"/>
