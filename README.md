# ClinicCare — Hệ thống Quản lý & Đặt lịch Khám bệnh (Java Web)

Đồ án môn **Phát triển ứng dụng Java** (Nhóm 5 — 5 thành viên).

## Công nghệ sử dụng
- **Backend:** Java 17+, Jakarta Servlet 6.0, JSP, JSTL 3.0, JDBC (mô hình MVC), chạy trên **Apache Tomcat 10.1**.
- **Database:** MySQL 8 (13 bảng chuẩn hóa + Transaction).
- **Frontend:** Bootstrap 5, Bootstrap Icons, Fetch API (AJAX), Chart.js.
- **Tính năng nâng cấp v2.0:**
  1. Load khung giờ trống real-time bằng **AJAX + JSON (Gson)**.
  2. **Hồ sơ người thân** (đặt khám hộ) + **Check-in mã QR** tự động cấp số thứ tự (`queue_number`).
  3. **Kho thuốc & Kê đơn** tự động trừ tồn kho, tính tổng hóa đơn + **Xuất Đơn thuốc PDF (OpenPDF)**.
  4. **Thanh toán VietQR động** + **Gửi Email xác nhận & nhắc lịch tự động (Jakarta Mail + ScheduledExecutorService)** + **Xuất báo cáo doanh thu Excel (Apache POI)**.

## Hướng dẫn Import & Chạy trên Eclipse (Tomcat v10.1)
1. **Import Database:**
   - Đảm bảo dịch vụ `MySQL80` đang chạy (`Running`).
   - Mở **MySQL Workbench** → mở file `database/clinic_db.sql` → bấm **Execute (⚡)** để tạo database `clinic_booking` (13 bảng + dữ liệu mẫu).
2. **Import Project vào Eclipse:**
   - **File → Import... → Maven → Existing Maven Projects → Next**.
   - Chọn thư mục `ClinicBooking` → bấm **Finish**.
   - Đợi Eclipse tải xong các thư viện Maven (nhìn thanh tiến trình góc dưới phải).
3. **Sửa mật khẩu MySQL:**
   - Mở `src/main/java/dal/DBContext.java`, sửa biến `PASS` khớp với mật khẩu `root` MySQL máy bạn.
   - Chuột phải `DBContext.java` → **Run As → Java Application** để kiểm tra in ra `KET NOI MYSQL THANH CONG: clinic_booking`.
4. **Kiểm tra Deployment Assembly:**
   - Chuột phải project `ClinicBooking` → **Properties → Deployment Assembly** → đảm bảo có `Maven Dependencies` trỏ tới `WEB-INF/lib`.
5. **Chạy trên Server:**
   - Chuột phải `ClinicBooking` → **Run As → Run on Server** → chọn **Tomcat v10.1 Server at localhost** → **Finish**.
   - Truy cập: `http://localhost:8080/ClinicBooking/`

## Tài khoản Demo (Mật khẩu chung: `123456`)
- **Admin:** `admin@clinic.vn`
- **Bác sĩ:** `bs.an@clinic.vn`, `bs.binh@clinic.vn`, `bs.cuong@clinic.vn`, `bs.ha@clinic.vn`
- **Bệnh nhân:** `patient@clinic.vn`
