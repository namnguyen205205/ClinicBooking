-- Fresh installation only. Never drops existing data; existing tables cause an error.
CREATE DATABASE IF NOT EXISTS clinic_booking CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE clinic_booking;

-- 1. Tai khoan nguoi dung (Benh nhan, Bac si, Admin)
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    gender ENUM('MALE', 'FEMALE', 'OTHER') DEFAULT 'OTHER',
    dob DATE,
    address VARCHAR(255),
    avatar VARCHAR(255) DEFAULT 'assets/images/default-avatar.png',
    role ENUM('PATIENT', 'DOCTOR', 'ADMIN') NOT NULL DEFAULT 'PATIENT',
    status TINYINT(1) NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Ho so nguoi kham (Dat kham cho ban than hoac nguoi than)
CREATE TABLE patient_profiles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    relationship ENUM('SELF', 'PARENT', 'CHILD', 'SPOUSE', 'OTHER') NOT NULL DEFAULT 'SELF',
    gender ENUM('MALE', 'FEMALE', 'OTHER') DEFAULT 'OTHER',
    dob DATE,
    phone VARCHAR(20),
    id_card VARCHAR(20),
    medical_history TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 3. Chuyen khoa
CREATE TABLE specialties (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    image VARCHAR(255),
    status TINYINT(1) NOT NULL DEFAULT 1
);

-- 4. Ho so chuyen mon bac si
CREATE TABLE doctors (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    specialty_id INT NOT NULL,
    degree VARCHAR(100) NOT NULL,
    experience_years INT DEFAULT 1,
    consultation_fee DECIMAL(12, 0) NOT NULL DEFAULT 200000,
    room_number VARCHAR(20),
    bio TEXT,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (specialty_id) REFERENCES specialties(id)
);

-- 5. Dich vu kham / xet nghiem
CREATE TABLE services (
    id INT AUTO_INCREMENT PRIMARY KEY,
    specialty_id INT NOT NULL,
    name VARCHAR(150) NOT NULL,
    price DECIMAL(12, 0) NOT NULL,
    duration_minutes INT DEFAULT 30,
    description TEXT,
    status TINYINT(1) NOT NULL DEFAULT 1,
    FOREIGN KEY (specialty_id) REFERENCES specialties(id)
);

-- 6. Khung gio kham co dinh
CREATE TABLE time_slots (
    id INT AUTO_INCREMENT PRIMARY KEY,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    shift ENUM('MORNING', 'AFTERNOON') NOT NULL
);

-- 7. Lich truc cua bac si
CREATE TABLE doctor_schedules (
    id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_id INT NOT NULL,
    work_date DATE NOT NULL,
    shift ENUM('MORNING', 'AFTERNOON', 'FULL_DAY') NOT NULL DEFAULT 'FULL_DAY',
    status TINYINT(1) NOT NULL DEFAULT 1,
    UNIQUE KEY uk_doctor_date (doctor_id, work_date),
    FOREIGN KEY (doctor_id) REFERENCES doctors(id) ON DELETE CASCADE
);

-- 8. Lich hen kham benh
CREATE TABLE appointments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    booking_code VARCHAR(20) NOT NULL UNIQUE,
    patient_id INT NOT NULL,
    patient_profile_id INT NOT NULL,
    doctor_id INT NOT NULL,
    service_id INT NULL,
    appointment_date DATE NOT NULL,
    slot_id INT NOT NULL,
    symptoms TEXT,
    queue_number INT NULL,
    status ENUM('PENDING', 'CONFIRMED', 'CHECKED_IN', 'COMPLETED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
    reminded TINYINT(1) NOT NULL DEFAULT 0,
    cancel_reason VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES users(id),
    FOREIGN KEY (patient_profile_id) REFERENCES patient_profiles(id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(id),
    FOREIGN KEY (service_id) REFERENCES services(id),
    FOREIGN KEY (slot_id) REFERENCES time_slots(id)
);

-- 9. Ho so benh an
CREATE TABLE medical_records (
    id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT NOT NULL UNIQUE,
    diagnosis TEXT NOT NULL,
    doctor_notes TEXT,
    re_exam_date DATE NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE CASCADE
);

-- 10. Danh muc kho thuoc
CREATE TABLE medicines (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(30) NOT NULL UNIQUE,
    name VARCHAR(150) NOT NULL,
    unit VARCHAR(30) NOT NULL,
    unit_price DECIMAL(12, 0) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0,
    description VARCHAR(255),
    status TINYINT(1) NOT NULL DEFAULT 1
);

-- 11. Chi tiet don thuoc
CREATE TABLE prescription_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    medical_record_id INT NOT NULL,
    medicine_id INT NOT NULL,
    quantity INT NOT NULL,
    dosage VARCHAR(255) NOT NULL,
    unit_price DECIMAL(12, 0) NOT NULL,
    FOREIGN KEY (medical_record_id) REFERENCES medical_records(id) ON DELETE CASCADE,
    FOREIGN KEY (medicine_id) REFERENCES medicines(id)
);

-- 12. Hoa don thanh toan
CREATE TABLE invoices (
    id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT NOT NULL UNIQUE,
    consultation_fee DECIMAL(12, 0) NOT NULL DEFAULT 0,
    service_fee DECIMAL(12, 0) NOT NULL DEFAULT 0,
    medicine_fee DECIMAL(12, 0) NOT NULL DEFAULT 0,
    total_amount DECIMAL(12, 0) NOT NULL DEFAULT 0,
    payment_method ENUM('CASH', 'VIETQR', 'VNPAY') DEFAULT 'CASH',
    payment_status ENUM('UNPAID', 'PAID') NOT NULL DEFAULT 'UNPAID',
    paid_at TIMESTAMP NULL,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE CASCADE
);

-- 13. Danh gia bac si
CREATE TABLE reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT NOT NULL UNIQUE,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (appointment_id) REFERENCES appointments(id) ON DELETE CASCADE,
    FOREIGN KEY (patient_id) REFERENCES users(id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(id)
);

-- ================= DU LIEU MAU (Mat khau tat ca tai khoan: 123456) =================
INSERT INTO users (full_name, email, password_hash, phone, gender, role) VALUES
('Quản trị viên', 'admin@clinic.vn', SHA2('123456', 256), '0901000001', 'MALE', 'ADMIN'),
('BS. Nguyễn Văn An', 'bs.an@clinic.vn', SHA2('123456', 256), '0901000002', 'MALE', 'DOCTOR'),
('BS. Trần Thị Bình', 'bs.binh@clinic.vn', SHA2('123456', 256), '0901000003', 'FEMALE', 'DOCTOR'),
('BS. Lê Minh Cường', 'bs.cuong@clinic.vn', SHA2('123456', 256), '0901000004', 'MALE', 'DOCTOR'),
('BS. Phạm Thu Hà', 'bs.ha@clinic.vn', SHA2('123456', 256), '0901000005', 'FEMALE', 'DOCTOR'),
('Nguyễn Minh Khôi', 'patient@clinic.vn', SHA2('123456', 256), '0909888777', 'MALE', 'PATIENT');

INSERT INTO patient_profiles (user_id, full_name, relationship, gender, dob, phone, id_card, medical_history) VALUES
(6, 'Nguyễn Minh Khôi', 'SELF', 'MALE', '2003-05-12', '0909888777', '079203001234', 'Không có tiền sử dị ứng'),
(6, 'Nguyễn Văn Hùng', 'PARENT', 'MALE', '1970-09-20', '0909111222', '079070005678', 'Huyết áp cao nhẹ, theo dõi định kỳ');

INSERT INTO specialties (name, description) VALUES
('Nội tổng quát', 'Khám và điều trị các bệnh lý nội khoa tổng quát, tầm soát sức khỏe định kỳ'),
('Tai - Mũi - Họng', 'Chẩn đoán và điều trị bệnh lý tai mũi họng, nội soi ống mềm'),
('Da liễu', 'Khám và điều trị các bệnh ngoài da, viêm da dị ứng, chăm sóc da'),
('Răng - Hàm - Mặt', 'Khám nha khoa tổng quát, lấy cao răng, điều trị tủy và chỉnh nha');

INSERT INTO doctors (user_id, specialty_id, degree, experience_years, consultation_fee, room_number, bio) VALUES
(2, 1, 'ThS. BS. Nội khoa', 12, 250000, 'P.101', '12 năm kinh nghiệm tại bệnh viện tuyến trung ương, chuyên sâu tim mạch và nội tiết.'),
(3, 2, 'BS. CKI Tai Mũi Họng', 9, 220000, 'P.102', 'Chuyên sâu nội soi Tai Mũi Họng và điều trị viêm xoang mãn tính.'),
(4, 4, 'BS. Răng Hàm Mặt', 7, 200000, 'P.201', 'Tận tâm trong điều trị nha khoa tổng quát, phục hình răng sứ thẩm mỹ.'),
(5, 3, 'ThS. BS. Da liễu', 8, 230000, 'P.202', 'Chuyên điều trị mụn, viêm da cơ địa và phục hồi da liễu công nghệ cao.');

INSERT INTO services (specialty_id, name, price, duration_minutes, description) VALUES
(1, 'Xét nghiệm máu tổng quát', 180000, 20, 'Kiểm tra công thức máu, đường huyết, chức năng gan thận'),
(1, 'Điện tâm đồ (ECG)', 120000, 15, 'Đo và đánh giá nhịp tim cơ bản'),
(2, 'Nội soi Tai - Mũi - Họng', 200000, 15, 'Nội soi ống mềm độ phân giải cao không đau'),
(3, 'Soi da chuyên sâu', 150000, 20, 'Phân tích tình trạng da và tư vấn phác đồ'),
(4, 'Lấy cao răng & đánh bóng', 150000, 30, 'Làm sạch mảng bám bằng máy siêu âm');

INSERT INTO time_slots (start_time, end_time, shift) VALUES
('08:00:00', '08:30:00', 'MORNING'),
('08:30:00', '09:00:00', 'MORNING'),
('09:00:00', '09:30:00', 'MORNING'),
('09:30:00', '10:00:00', 'MORNING'),
('10:00:00', '10:30:00', 'MORNING'),
('10:30:00', '11:00:00', 'MORNING'),
('13:30:00', '14:00:00', 'AFTERNOON'),
('14:00:00', '14:30:00', 'AFTERNOON'),
('14:30:00', '15:00:00', 'AFTERNOON'),
('15:00:00', '15:30:00', 'AFTERNOON'),
('15:30:00', '16:00:00', 'AFTERNOON'),
('16:00:00', '16:30:00', 'AFTERNOON');

INSERT INTO medicines (code, name, unit, unit_price, stock_quantity, description) VALUES
('MED001', 'Paracetamol 500mg', 'Viên', 2000, 500, 'Hạ sốt, giảm đau nhẹ đến vừa'),
('MED002', 'Augmentin 625mg', 'Viên', 18000, 200, 'Kháng sinh phổ rộng điều trị nhiễm khuẩn'),
('MED003', 'Vitamin C 500mg', 'Viên', 3000, 400, 'Tăng cường sức đề kháng'),
('MED004', 'Xịt mũi Xisat', 'Lọ', 35000, 120, 'Vệ sinh mũi xoang hằng ngày'),
('MED005', 'Nước súc miệng Listerine', 'Chai', 65000, 80, 'Kháng khuẩn khoang miệng'),
('MED006', 'Cetirizin 10mg', 'Viên', 4000, 300, 'Giảm triệu chứng dị ứng, mề đay');

-- Du lieu mau lich hen, benh an, hoa don & danh gia de test Dashboard ngay
INSERT INTO appointments (booking_code, patient_id, patient_profile_id, doctor_id, service_id, appointment_date, slot_id, symptoms, queue_number, status) VALUES
('CLN20260001', 6, 1, 1, 1, CURDATE() - INTERVAL 5 DAY, 1, 'Mệt mỏi, chóng mặt nhẹ vào buổi sáng', 1, 'COMPLETED'),
('CLN20260002', 6, 2, 2, 3, CURDATE() - INTERVAL 2 DAY, 3, 'Nghẹt mũi, đau vùng trán kéo dài', 1, 'COMPLETED'),
('CLN20260003', 6, 1, 1, NULL, CURDATE(), 2, 'Tái khám kiểm tra sức khỏe tổng quát', 1, 'CHECKED_IN'),
('CLN20260004', 6, 2, 3, 5, CURDATE(), 4, 'Đau nhẹ răng hàm dưới, cần lấy cao răng', NULL, 'CONFIRMED');

INSERT INTO medical_records (appointment_id, diagnosis, doctor_notes, re_exam_date) VALUES
(1, 'Suy nhược cơ thể nhẹ do thiếu ngủ', 'Ngủ đủ 8 tiếng/ngày, uống nhiều nước, bổ sung vitamin.', CURDATE() + INTERVAL 14 DAY),
(2, 'Viêm xoang sàng cấp', 'Hạn chế tiếp xúc khói bụi, rửa mũi bằng nước muối sinh lý sáng tối.', CURDATE() + INTERVAL 7 DAY);

INSERT INTO prescription_items (medical_record_id, medicine_id, quantity, dosage, unit_price) VALUES
(1, 3, 20, 'Ngày uống 2 lần, mỗi lần 1 viên sau ăn sáng & trưa', 3000),
(2, 2, 14, 'Sáng 1 viên, tối 1 viên sau ăn', 18000),
(2, 4, 1, 'Xịt mũi ngày 3 lần', 35000);

INSERT INTO invoices (appointment_id, consultation_fee, service_fee, medicine_fee, total_amount, payment_method, payment_status, paid_at) VALUES
(1, 250000, 180000, 60000, 490000, 'VIETQR', 'PAID', NOW() - INTERVAL 5 DAY),
(2, 220000, 200000, 287000, 707000, 'CASH', 'PAID', NOW() - INTERVAL 2 DAY);

INSERT INTO reviews (appointment_id, patient_id, doctor_id, rating, comment) VALUES
(1, 6, 1, 5, 'Bác sĩ An tư vấn rất kỹ, nhiệt tình và chu đáo!'),
(2, 6, 2, 5, 'Nội soi nhẹ nhàng không đau, phòng khám sạch sẽ.');
