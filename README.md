# Phòng khám Đa khoa Minh Tâm — Hệ thống Quản lý & Đặt lịch Khám bệnh (Java Web)

Đồ án môn **Phát triển ứng dụng Java** — **Nhóm 5** (05 thành viên).

## Danh sách thành viên & Phân công phụ trách

| STT | Họ và tên | Vai trò / Phân hệ phụ trách | Bảng CSDL & Module chính |
| :---: | :--- | :--- | :--- |
| 1 | **Nguyễn Văn Nam** *(Trưởng nhóm)* | Nền tảng MVC, Bảo mật, Đăng nhập/Đăng ký & Email nhắc lịch | `users`, `DBContext`, `SecurityFilter` (CSRF), `AuthFilter`, `PasswordUtil` (BCrypt), `Login/Register/Logout`, `EmailUtil`, `ReminderSchedulerListener`, Layout chung |
| 2 | **Nguyễn Văn Hiếu** | Trang chủ, Chuyên khoa, Dịch vụ & Tìm kiếm / Phân trang Bác sĩ | `specialties`, `doctors`, `services`, `HomeServlet`, `DoctorListServlet` (lọc đa tiêu chí + phân trang), `DoctorDetailServlet`, `AdminDoctorServlet`, `AdminSpecialtyServlet` |
| 3 | **Hồ Quang Mạnh** | Phân hệ Bệnh nhân: Hồ sơ Người thân, Đặt lịch AJAX & Đánh giá | `patient_profiles`, `time_slots`, `doctor_schedules`, `reviews`, `AvailableSlotsApiServlet` (JSON), `ProfileServlet`, `BookingServlet` (Transaction chống trùng), `MyAppointmentsServlet`, `ReviewServlet` |
| 4 | **Nguyễn Phúc Quân** | Phân hệ Bác sĩ: Khám bệnh, Kê đơn trừ Kho thuốc & Đơn thuốc PDF | `medical_records`, `medicines`, `prescription_items`, `DoctorScheduleServlet`, `ExamRecordServlet` (Transaction 4 bảng), `RecordDetailServlet`, `AdminMedicineServlet`, `PrescriptionPdfServlet` (OpenPDF) |
| 5 | **Nguyễn Văn Quốc** | Quầy Tiếp đón (Cấp STT), Sổ Lịch hẹn, Viện phí VietQR & Báo cáo | `appointments` (tiếp đón/sổ hẹn), `invoices`, `AdminCheckInServlet` (cấp STT + in phiếu), `AdminAppointmentServlet`, `AdminInvoiceServlet` (VietQR), `DashboardServlet` (Chart.js), `ExportRevenueExcelServlet` (Apache POI) |

## Công nghệ sử dụng
- **Backend:** Java 17+, Jakarta Servlet 6.0, JSP, JSTL 3.0, JDBC thuần theo mô hình **MVC**, triển khai trên **Apache Tomcat 10.1**.
- **Database:** MySQL 8 (13 bảng chuẩn hóa, khóa dòng `SELECT ... FOR UPDATE` chống đặt trùng & cấp số thứ tự an toàn).
- **Bảo mật:** Mã hóa mật khẩu **BCrypt** (`jBCrypt`), CSRF Token trên mọi biểu mẫu `POST`, kiểm tra quyền sở hữu dữ liệu chống IDOR.
- **Tiện ích tích hợp:** Tải khung giờ trống bằng Fetch API + `Gson`, gửi mail nhắc lịch ngầm với `Jakarta Mail`, xuất toa thuốc PDF tiếng Việt bằng `OpenPDF`, thanh toán `VietQR`, thống kê `Chart.js` và xuất sổ doanh thu `.xlsx` bằng `Apache POI`.

## Hướng dẫn Import & Chạy trên Eclipse (Tomcat v10.1)
1. **Tạo CSDL MySQL:**
   - Đảm bảo dịch vụ `MySQL80` đang chạy (`Running`).
   - Mở **MySQL Workbench** → mở file `database/clinic_db.sql` → bấm **Execute** để tạo database `clinic_booking` (13 bảng + dữ liệu mẫu).
2. **Import Project vào Eclipse:**
   - **File → Import... → Maven → Existing Maven Projects → Next** → chọn thư mục `ClinicBooking` → **Finish**.
   - Nhấn `Alt + F5` (**Maven → Update Project**) để đồng bộ thư viện.
3. **Cấu hình mật khẩu MySQL (`CLINIC_DB_PASSWORD`):**
   - `DBContext.java` đọc mật khẩu qua biến môi trường hoặc VM Arguments (tránh lộ mật khẩu cứng trên GitHub).
   - Trên Eclipse: Nhấp đúp **`Tomcat v10.1 Server`** ở tab *Servers* → bấm **`Open launch configuration`** → tab **`Arguments`** → thêm vào ô *VM arguments*: `-DCLINIC_DB_PASSWORD=123456` *(thay bằng mật khẩu `root` MySQL máy bạn, nếu XAMPP không mật khẩu thì để `-DCLINIC_DB_PASSWORD=`)*.
   - Có thể test nhanh bằng cách chuột phải `DBContext.java` → **Run As → Run Configurations... → Arguments → VM arguments** điền `-DCLINIC_DB_PASSWORD=123456` → **Run**.
4. **Kiểm tra Deployment Assembly:**
   - Chuột phải project → **Properties → Deployment Assembly** → đảm bảo có `Maven Dependencies` trỏ vào `WEB-INF/lib`.
5. **Chạy ứng dụng:**
   - Chuột phải `ClinicBooking` → **Run As → Run on Server** → chọn **Tomcat v10.1 Server at localhost** → **Finish**.
   - Truy cập: `http://localhost:8080/ClinicBooking/`

## Tài khoản mẫu kiểm thử (Mật khẩu chung: `123456`)
- **Lễ tân / Quản trị:** `admin@clinic.vn`
- **Bác sĩ chuyên khoa:** `bs.an@clinic.vn`, `bs.binh@clinic.vn`, `bs.cuong@clinic.vn`, `bs.ha@clinic.vn`
- **Bệnh nhân:** `patient@clinic.vn`
