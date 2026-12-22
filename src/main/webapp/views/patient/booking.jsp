<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/views/common/header.jsp"><jsp:param name="title" value="Đăng ký lịch khám · Phòng khám Minh Tâm"/></jsp:include>

<div class="page-header">
    <div>
        <h1 class="page-title">Đăng ký lịch khám</h1>
        <p class="page-subtitle">Chọn bác sĩ và khung giờ còn trống, phiếu hẹn sẽ được xác nhận ngay sau khi gửi</p>
    </div>
</div>

<c:if test="${not empty error}">
    <div class="alert alert-danger py-2 small"><c:out value="${error}"/></div>
</c:if>

<form action="${pageContext.request.contextPath}/patient/booking" method="post" id="bookingForm">
    <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
    <input type="hidden" name="slotId" id="slotId" required>

    <div class="row g-4">
        <div class="col-lg-8">
            <div class="card p-4">
                <div class="mb-3">
                    <div class="d-flex justify-content-between align-items-center">
                        <label class="form-label mb-1" for="profileId">Người đi khám *</label>
                        <a href="${pageContext.request.contextPath}/patient/profiles" class="small text-decoration-none">+ Thêm hồ sơ người nhà</a>
                    </div>
                    <select name="profileId" id="profileId" class="form-select" required>
                        <c:forEach var="p" items="${profiles}">
                            <option value="${p.id}" data-name="${fn:escapeXml(p.fullName)}" data-rel="${p.relationshipLabel}">
                                <c:out value="${p.fullName}"/> (${p.relationshipLabel} · <c:out value="${p.phone}"/>)
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <div class="row g-3 mb-3">
                    <div class="col-md-7">
                        <label class="form-label" for="doctorId">Bác sĩ chuyên khoa *</label>
                        <select name="doctorId" id="doctorId" class="form-select" required>
                            <option value="">-- Chọn bác sĩ khám --</option>
                            <c:forEach var="d" items="${doctors}">
                                <option value="${d.id}"
                                        data-specialty="${d.specialtyId}"
                                        data-specialty-name="${fn:escapeXml(d.specialtyName)}"
                                        data-doc-name="${fn:escapeXml(d.fullName)}"
                                        data-room="${fn:escapeXml(d.roomNumber)}"
                                        data-fee="${d.consultationFee}"
                                        ${selectedDoctorId == d.id ? 'selected' : ''}>
                                    <c:out value="${d.fullName}"/> — <c:out value="${d.specialtyName}"/> (<fmt:formatNumber value="${d.consultationFee}" type="number"/>đ)
                                </option>
                            </c:forEach>
                        </select>
                    </div>
                    <div class="col-md-5">
                        <label class="form-label" for="appointmentDate">Ngày khám *</label>
                        <input type="date" name="appointmentDate" id="appointmentDate" class="form-control"
                               min="${today}" max="${maxDate}" value="${today}" required>
                    </div>
                </div>

                <div class="mb-3">
                    <label class="form-label">Khung giờ tiếp nhận *</label>
                    <div id="slotsContainer" aria-live="polite" class="p-3 rounded border bg-light">
                        <span class="text-muted small">Chọn bác sĩ và ngày khám để xem các khung giờ còn nhận bệnh.</span>
                    </div>
                </div>

                <div class="mb-3">
                    <label class="form-label" for="serviceId">Đăng ký kèm dịch vụ cận lâm sàng / thủ thuật (nếu cần)</label>
                    <select name="serviceId" id="serviceId" class="form-select">
                        <option value="" data-price="0" data-sv-name="Không đăng ký thêm">Chỉ khám lâm sàng với bác sĩ</option>
                        <c:forEach var="sv" items="${services}">
                            <option value="${sv.id}" data-specialty="${sv.specialtyId}" data-price="${sv.price}" data-sv-name="${fn:escapeXml(sv.name)}">
                                <c:out value="${sv.name}"/> (+<fmt:formatNumber value="${sv.price}" type="number"/>đ)
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <div class="mb-2">
                    <label class="form-label" for="symptoms">Triệu chứng hoặc yêu cầu khám *</label>
                    <textarea name="symptoms" id="symptoms" rows="3" maxlength="4000" class="form-control"
                              placeholder="Ví dụ: Đau họng, sốt nhẹ 2 ngày nay; hoặc tái khám kiểm tra huyết áp..." required></textarea>
                </div>
            </div>
        </div>

        <div class="col-lg-4">
            <div class="card summary-sticky">
                <div class="card-header">Tóm tắt phiếu đăng ký</div>
                <div class="card-body p-3">
                    <div class="summary-row">
                        <span class="text-muted">Người khám</span>
                        <span class="fw-semibold text-end" id="sumPatient">-</span>
                    </div>
                    <div class="summary-row">
                        <span class="text-muted">Chuyên khoa</span>
                        <span class="text-end" id="sumSpecialty">Chưa chọn</span>
                    </div>
                    <div class="summary-row">
                        <span class="text-muted">Bác sĩ / Phòng</span>
                        <span class="fw-semibold text-end" id="sumDoctor">Chưa chọn</span>
                    </div>
                    <div class="summary-row">
                        <span class="text-muted">Thời gian</span>
                        <span class="fw-semibold text-end" id="sumTime">Chưa chọn giờ</span>
                    </div>
                    <div class="summary-row">
                        <span class="text-muted">Phí khám lâm sàng</span>
                        <span class="price-text text-end" id="sumConsultFee">0 đ</span>
                    </div>
                    <div class="summary-row">
                        <span class="text-muted">Dịch vụ kèm theo</span>
                        <span class="price-text text-end" id="sumServiceFee">0 đ</span>
                    </div>
                    <div class="d-flex justify-content-between align-items-center pt-2 mt-2 border-top">
                        <span class="fw-semibold">Tạm tính (chưa gồm thuốc)</span>
                        <span class="fw-bold fs-5 price-text" style="color:#143247;" id="sumTotal">0 đ</span>
                    </div>

                    <div class="small text-muted mt-2 mb-3">
                        Thanh toán trực tiếp tại quầy thu ngân sau khi hoàn tất buổi khám.
                    </div>

                    <button type="submit" class="btn btn-primary w-100 py-2">
                        Gửi đăng ký lịch khám
                    </button>
                </div>
            </div>
        </div>
    </div>
</form>

<script>
    const ctx = '${pageContext.request.contextPath}';
    const profileSelect = document.getElementById('profileId');
    const doctorSelect = document.getElementById('doctorId');
    const dateInput = document.getElementById('appointmentDate');
    const serviceSelect = document.getElementById('serviceId');
    const slotsContainer = document.getElementById('slotsContainer');
    const slotInput = document.getElementById('slotId');
    let selectedSlotLabel = '';
    let loadVersion = 0;

    function fmtVnd(n) {
        return Number(n || 0).toLocaleString('vi-VN') + ' đ';
    }

    function updateSummary() {
        const pOpt = profileSelect.selectedOptions[0];
        document.getElementById('sumPatient').textContent = pOpt ? (pOpt.dataset.name + ' (' + pOpt.dataset.rel + ')') : '-';

        const dOpt = doctorSelect.selectedOptions[0];
        const consultFee = dOpt && dOpt.value ? Number(dOpt.dataset.fee || 0) : 0;
        if (dOpt && dOpt.value) {
            document.getElementById('sumSpecialty').textContent = dOpt.dataset.specialtyName || '';
            document.getElementById('sumDoctor').textContent = dOpt.dataset.docName + ' · ' + dOpt.dataset.room;
        } else {
            document.getElementById('sumSpecialty').textContent = 'Chưa chọn';
            document.getElementById('sumDoctor').textContent = 'Chưa chọn';
        }

        const dateVal = dateInput.value || '';
        document.getElementById('sumTime').textContent = selectedSlotLabel
            ? (selectedSlotLabel + ' (' + dateVal + ')')
            : (dateVal ? 'Ngày ' + dateVal + ' · Chưa chọn giờ' : 'Chưa chọn giờ');

        const svOpt = serviceSelect.selectedOptions[0];
        const serviceFee = svOpt ? Number(svOpt.dataset.price || 0) : 0;

        document.getElementById('sumConsultFee').textContent = fmtVnd(consultFee);
        document.getElementById('sumServiceFee').textContent = fmtVnd(serviceFee);
        document.getElementById('sumTotal').textContent = fmtVnd(consultFee + serviceFee);
    }

    function filterServices() {
        const specialty = doctorSelect.selectedOptions[0]?.dataset.specialty;
        serviceSelect.value = '';
        Array.from(serviceSelect.options).forEach(option => {
            option.hidden = !!option.value && option.dataset.specialty !== specialty;
            option.disabled = option.hidden;
        });
        updateSummary();
    }

    function renderShiftGroup(title, list) {
        if (!list.length) return null;
        const wrap = document.createElement('div');
        wrap.className = 'mb-2';
        const heading = document.createElement('div');
        heading.className = 'slot-group-title';
        heading.textContent = title;
        wrap.appendChild(heading);

        const grid = document.createElement('div');
        grid.className = 'd-flex flex-wrap gap-2';
        list.forEach(s => {
            const btn = document.createElement('button');
            btn.type = 'button';
            btn.className = 'slot-btn';
            btn.textContent = s.label + (s.expired ? ' (Qua giờ)' : s.booked ? ' (Đã đặt)' : '');
            btn.setAttribute('aria-pressed', 'false');
            btn.disabled = s.booked;
            if (!s.booked) {
                btn.onclick = () => {
                    document.querySelectorAll('.slot-btn').forEach(b => {
                        b.classList.remove('active-slot');
                        b.setAttribute('aria-pressed', 'false');
                    });
                    btn.classList.add('active-slot');
                    btn.setAttribute('aria-pressed', 'true');
                    slotInput.value = s.id;
                    selectedSlotLabel = s.label;
                    updateSummary();
                };
            }
            grid.appendChild(btn);
        });
        wrap.appendChild(grid);
        return wrap;
    }

    async function loadSlots() {
        const version = ++loadVersion;
        const doctorId = doctorSelect.value;
        const date = dateInput.value;
        slotInput.value = '';
        selectedSlotLabel = '';
        updateSummary();

        if (!doctorId || !date) {
            slotsContainer.innerHTML = '<span class="text-muted small">Chọn bác sĩ và ngày khám để xem các khung giờ còn nhận bệnh.</span>';
            return;
        }
        slotsContainer.innerHTML = '<span class="text-muted small">Đang kiểm tra lịch trực của bác sĩ...</span>';
        try {
            const res = await fetch(ctx + '/api/available-slots?doctorId=' + encodeURIComponent(doctorId) + '&date=' + encodeURIComponent(date));
            const slots = await res.json();
            if (version !== loadVersion) return;
            if (!res.ok) throw new Error(slots.error || 'Không tải được lịch trực.');
            if (!slots.length) {
                slotsContainer.innerHTML = '<span class="text-danger small">Bác sĩ nghỉ trực trong ngày này. Vui lòng chọn ngày khác.</span>';
                return;
            }
            slotsContainer.innerHTML = '';
            const morning = slots.filter(s => s.shift === 'MORNING');
            const afternoon = slots.filter(s => s.shift !== 'MORNING');
            const g1 = renderShiftGroup('Buổi sáng', morning);
            const g2 = renderShiftGroup('Buổi chiều', afternoon);
            if (g1) slotsContainer.appendChild(g1);
            if (g2) slotsContainer.appendChild(g2);
        } catch (err) {
            if (version !== loadVersion) return;
            slotsContainer.innerHTML = '';
            const span = document.createElement('span');
            span.className = 'text-danger small';
            span.textContent = err.message || 'Không tải được lịch trực, vui lòng thử lại.';
            slotsContainer.appendChild(span);
        }
    }

    profileSelect.addEventListener('change', updateSummary);
    serviceSelect.addEventListener('change', updateSummary);
    doctorSelect.addEventListener('change', () => { filterServices(); loadSlots(); });
    dateInput.addEventListener('change', loadSlots);
    document.getElementById('bookingForm').addEventListener('submit', e => {
        if (!slotInput.value) {
            e.preventDefault();
            alert('Bạn vui lòng chọn một khung giờ khám còn trống.');
        }
    });

    filterServices();
    if (doctorSelect.value) loadSlots();
</script>

<jsp:include page="/views/common/footer.jsp"/>
