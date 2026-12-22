package dal;

import model.Appointment;

import java.sql.*;
import java.time.LocalDate;
import java.util.*;

public class AppointmentDAO {

    private static final String BASE_SELECT = """
        SELECT a.*,
               p.full_name AS patient_name, p.phone AS patient_phone, p.relationship,
               p.gender AS patient_gender, p.dob AS patient_dob, p.medical_history AS patient_medical_history,
               du.full_name AS doctor_name, s.name AS specialty_name, d.room_number,
               d.consultation_fee,
               sv.name AS service_name, COALESCE(sv.price, 0) AS service_fee,
               CONCAT(TIME_FORMAT(ts.start_time, '%H:%i'), ' - ', TIME_FORMAT(ts.end_time, '%H:%i')) AS slot_label,
               (SELECT COUNT(*) FROM reviews rv WHERE rv.appointment_id = a.id) AS has_review,
               (SELECT COUNT(*) FROM medical_records mr WHERE mr.appointment_id = a.id) AS has_record
        FROM appointments a
        JOIN patient_profiles p ON a.patient_profile_id = p.id
        JOIN doctors d ON a.doctor_id = d.id
        JOIN users du ON d.user_id = du.id
        JOIN specialties s ON d.specialty_id = s.id
        JOIN time_slots ts ON a.slot_id = ts.id
        LEFT JOIN services sv ON a.service_id = sv.id
        """;

    public String createBooking(int patientId, int profileId, int doctorId, Integer serviceId,
                                java.sql.Date appointmentDate, int slotId, String symptoms) {
        if (appointmentDate == null) return null;
        util.Validation.bookingDate(appointmentDate.toString());
        symptoms = util.Validation.text(symptoms, "Triệu chứng", 4000);
        String checkSql = """
            SELECT id FROM appointments
            WHERE doctor_id = ? AND appointment_date = ? AND slot_id = ?
              AND status <> 'CANCELLED'
            FOR UPDATE
            """;
        String insertSql = """
            INSERT INTO appointments (booking_code, patient_id, patient_profile_id, doctor_id,
                                      service_id, appointment_date, slot_id, symptoms, status)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'CONFIRMED')
            """;

        try (Connection conn = DBContext.getConnection()) {
            conn.setAutoCommit(false);
            try {
                // Serialize reservations on an existing doctor row, including the first booking.
                if (!lockDoctor(conn, doctorId)) { conn.rollback(); return null; }
                String eligible = """
                    SELECT 1 FROM doctors d
                    JOIN users u ON u.id = d.user_id AND u.status = 1
                    JOIN specialties sp ON sp.id = d.specialty_id AND sp.status = 1
                    JOIN patient_profiles p ON p.id = ? AND p.user_id = ?
                    JOIN time_slots ts ON ts.id = ?
                    LEFT JOIN doctor_schedules ds ON ds.doctor_id = d.id AND ds.work_date = ?
                    WHERE d.id = ?
                      AND (ds.id IS NULL OR (ds.status = 1 AND (ds.shift = 'FULL_DAY' OR ds.shift = ts.shift)))
                    """;
                try (PreparedStatement ps = conn.prepareStatement(eligible)) {
                    ps.setInt(1, profileId); ps.setInt(2, patientId); ps.setInt(3, slotId);
                    ps.setDate(4, appointmentDate); ps.setInt(5, doctorId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next()) { conn.rollback(); return null; }
                    }
                }
                try (PreparedStatement ps = conn.prepareStatement("SELECT start_time FROM time_slots WHERE id = ?")) {
                    ps.setInt(1, slotId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (!rs.next() || !appointmentDate.toLocalDate().atTime(rs.getTime(1).toLocalTime())
                                .isAfter(java.time.LocalDateTime.now(util.Validation.CLINIC_ZONE))) {
                            conn.rollback(); return null;
                        }
                    }
                }
                if (serviceId != null) {
                    try (PreparedStatement ps = conn.prepareStatement("SELECT 1 FROM services s JOIN doctors d ON d.specialty_id = s.specialty_id WHERE s.id = ? AND d.id = ? AND s.status = 1")) {
                        ps.setInt(1, serviceId); ps.setInt(2, doctorId);
                        try (ResultSet rs = ps.executeQuery()) {
                            if (!rs.next()) { conn.rollback(); return null; }
                        }
                    }
                }
                try (PreparedStatement checkPs = conn.prepareStatement(checkSql)) {
                    checkPs.setInt(1, doctorId);
                    checkPs.setDate(2, appointmentDate);
                    checkPs.setInt(3, slotId);
                    try (ResultSet rs = checkPs.executeQuery()) {
                        if (rs.next()) {
                            conn.rollback();
                            return null; // Khung gio da co nguoi dat
                        }
                    }
                }

                String datePart = appointmentDate.toLocalDate().format(java.time.format.DateTimeFormatter.ofPattern("yyMMdd"));
                String bookingCode = generateReadableCode(conn, datePart);

                try (PreparedStatement insPs = conn.prepareStatement(insertSql)) {
                    insPs.setString(1, bookingCode);
                    insPs.setInt(2, patientId);
                    insPs.setInt(3, profileId);
                    insPs.setInt(4, doctorId);
                    if (serviceId != null && serviceId > 0) {
                        insPs.setInt(5, serviceId);
                    } else {
                        insPs.setNull(5, Types.INTEGER);
                    }
                    insPs.setDate(6, appointmentDate);
                    insPs.setInt(7, slotId);
                    insPs.setString(8, symptoms);
                    insPs.executeUpdate();
                }

                conn.commit();
                return bookingCode;
            } catch (Exception e) {
                conn.rollback();
                e.printStackTrace();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Appointment> getByPatientId(int patientId) {
        List<Appointment> list = new ArrayList<>();
        String sql = BASE_SELECT + " WHERE a.patient_id = ? ORDER BY a.appointment_date DESC, a.id DESC";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, patientId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Appointment> getByDoctorAndDate(int doctorId, java.sql.Date date) {
        List<Appointment> list = new ArrayList<>();
        String sql = BASE_SELECT + """
            WHERE a.doctor_id = ? AND (? IS NULL OR a.appointment_date = ?)
            ORDER BY FIELD(a.status, 'CHECKED_IN', 'CONFIRMED', 'PENDING', 'COMPLETED', 'CANCELLED'),
                     COALESCE(a.queue_number, 999), ts.start_time ASC
            """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            if (date != null) {
                ps.setDate(2, date);
                ps.setDate(3, date);
            } else {
                ps.setNull(2, Types.DATE);
                ps.setNull(3, Types.DATE);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Appointment> getAll(String statusFilter) {
        return searchAdmin(statusFilter, null, null);
    }

    public List<Appointment> searchAdmin(String statusFilter, String keyword, java.sql.Date filterDate) {
        List<Appointment> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(BASE_SELECT).append(" WHERE 1=1 ");
        List<Object> params = new ArrayList<>();

        if (statusFilter != null && !statusFilter.isBlank()) {
            sql.append(" AND a.status = ? ");
            params.add(statusFilter.trim());
        }
        if (filterDate != null) {
            sql.append(" AND a.appointment_date = ? ");
            params.add(filterDate);
        }
        if (keyword != null && !keyword.isBlank()) {
            String kw = "%" + keyword.trim() + "%";
            sql.append(" AND (a.booking_code LIKE ? OR p.full_name LIKE ? OR p.phone LIKE ? OR du.full_name LIKE ?) ");
            params.add(kw);
            params.add(kw);
            params.add(kw);
            params.add(kw);
        }
        sql.append(" ORDER BY a.appointment_date DESC, ts.start_time ASC, a.id DESC");

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Appointment> getTodayForReception(String status, String keyword) {
        List<Appointment> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(BASE_SELECT)
                .append(" WHERE a.appointment_date = ? AND a.status = ? ");
        List<Object> params = new ArrayList<>();
        params.add(java.sql.Date.valueOf(util.Validation.today()));
        params.add(status);

        if (keyword != null && !keyword.isBlank()) {
            String kw = "%" + keyword.trim() + "%";
            sql.append(" AND (a.booking_code LIKE ? OR p.full_name LIKE ? OR p.phone LIKE ?) ");
            params.add(kw);
            params.add(kw);
            params.add(kw);
        }
        if ("CHECKED_IN".equals(status)) {
            sql.append(" ORDER BY d.room_number ASC, COALESCE(a.queue_number, 999) ASC ");
        } else {
            sql.append(" ORDER BY ts.start_time ASC, a.id ASC ");
        }
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapRow(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public Appointment getById(int id) {
        String sql = BASE_SELECT + " WHERE a.id = ?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public Appointment getByBookingCode(String bookingCode) {
        String sql = BASE_SELECT + " WHERE a.booking_code = ?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, bookingCode.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean cancelByPatient(int appointmentId, int patientId, String reason) {
        String findSql = """
            SELECT a.appointment_date, ts.start_time
            FROM appointments a
            JOIN time_slots ts ON ts.id = a.slot_id
            WHERE a.id = ? AND a.patient_id = ? AND a.status IN ('PENDING', 'CONFIRMED')
            """;
        String updSql = """
            UPDATE appointments
            SET status = 'CANCELLED', cancel_reason = ?
            WHERE id = ? AND patient_id = ? AND status IN ('PENDING', 'CONFIRMED')
            """;
        try (Connection conn = DBContext.getConnection()) {
            try (PreparedStatement fps = conn.prepareStatement(findSql)) {
                fps.setInt(1, appointmentId);
                fps.setInt(2, patientId);
                try (ResultSet rs = fps.executeQuery()) {
                    if (!rs.next()) return false;
                    java.time.LocalDateTime slotStart = rs.getDate(1).toLocalDate().atTime(rs.getTime(2).toLocalTime());
                    if (!slotStart.isAfter(java.time.LocalDateTime.now(util.Validation.CLINIC_ZONE))) {
                        return false; // Khong huy lich da qua gio kham
                    }
                }
            }
            try (PreparedStatement ps = conn.prepareStatement(updSql)) {
                ps.setString(1, reason);
                ps.setInt(2, appointmentId);
                ps.setInt(3, patientId);
                return ps.executeUpdate() > 0;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateStatusByAdmin(int appointmentId, String status) {
        if (!"CANCELLED".equals(status) && !"CONFIRMED".equals(status)) return false;
        String sql = "UPDATE appointments SET status = ? WHERE id = ? AND status IN ('PENDING', 'CONFIRMED')";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, appointmentId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    // Check-in bang ma QR (booking_code) va tu dong cap so thu tu trong ngay theo bac si
    public Appointment checkInByCode(String bookingCode) {
        String findSql = "SELECT id, doctor_id, appointment_date, status FROM appointments WHERE booking_code = ? FOR UPDATE";
        String maxQSql = "SELECT COALESCE(MAX(queue_number), 0) FROM appointments WHERE doctor_id = ? AND appointment_date = ?";
        String updSql = "UPDATE appointments SET status = 'CHECKED_IN', queue_number = ? WHERE id = ?";

        try (Connection conn = DBContext.getConnection()) {
            // The lookup before locking must not pin an old MAX(queue_number) snapshot.
            conn.setTransactionIsolation(Connection.TRANSACTION_READ_COMMITTED);
            conn.setAutoCommit(false);
            // Use the same lock order as booking: doctor first, then appointment.
            try (PreparedStatement owner = conn.prepareStatement("SELECT doctor_id FROM appointments WHERE booking_code = ?")) {
                owner.setString(1, bookingCode.trim());
                try (ResultSet rs = owner.executeQuery()) {
                    if (!rs.next() || !lockDoctor(conn, rs.getInt(1))) { conn.rollback(); return null; }
                }
            }
            try (PreparedStatement findPs = conn.prepareStatement(findSql)) {
                findPs.setString(1, bookingCode.trim());
                try (ResultSet rs = findPs.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return null;
                    }
                    int apptId = rs.getInt("id");
                    int doctorId = rs.getInt("doctor_id");
                    java.sql.Date apptDate = rs.getDate("appointment_date");
                    String st = rs.getString("status");
                    if (!apptDate.toLocalDate().equals(util.Validation.today())) {
                        conn.rollback(); return null;
                    }

                    if ("CHECKED_IN".equals(st)) {
                        conn.commit();
                        return getById(apptId);
                    }
                    if (!"PENDING".equals(st) && !"CONFIRMED".equals(st)) {
                        conn.rollback();
                        return null;
                    }

                    int nextQueue = 1;
                    try (PreparedStatement maxPs = conn.prepareStatement(maxQSql)) {
                        maxPs.setInt(1, doctorId);
                        maxPs.setDate(2, apptDate);
                        try (ResultSet qrs = maxPs.executeQuery()) {
                            if (qrs.next()) nextQueue = qrs.getInt(1) + 1;
                        }
                    }

                    try (PreparedStatement updPs = conn.prepareStatement(updSql)) {
                        updPs.setInt(1, nextQueue);
                        updPs.setInt(2, apptId);
                        updPs.executeUpdate();
                    }
                    conn.commit();
                    return getById(apptId);
                }
            } catch (Exception e) {
                conn.rollback();
                e.printStackTrace();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    private String generateReadableCode(Connection conn, String datePart) throws SQLException {
        String chars = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ";
        java.security.SecureRandom rnd = new java.security.SecureRandom();
        for (int attempt = 0; attempt < 10; attempt++) {
            StringBuilder suffix = new StringBuilder(4);
            for (int i = 0; i < 4; i++) {
                suffix.append(chars.charAt(rnd.nextInt(chars.length())));
            }
            String candidate = "PK" + datePart + "-" + suffix;
            try (PreparedStatement ps = conn.prepareStatement("SELECT 1 FROM appointments WHERE booking_code = ?")) {
                ps.setString(1, candidate);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) return candidate;
                }
            }
        }
        return "PK" + UUID.randomUUID().toString().replace("-", "").substring(0, 14).toUpperCase(Locale.ROOT);
    }

    private boolean lockDoctor(Connection conn, int doctorId) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement("SELECT id FROM doctors WHERE id = ? FOR UPDATE")) {
            ps.setInt(1, doctorId);
            try (ResultSet rs = ps.executeQuery()) { return rs.next(); }
        }
    }

    private Appointment mapRow(ResultSet rs) throws SQLException {
        Appointment a = new Appointment();
        a.setId(rs.getInt("id"));
        a.setBookingCode(rs.getString("booking_code"));
        a.setPatientId(rs.getInt("patient_id"));
        a.setPatientProfileId(rs.getInt("patient_profile_id"));
        a.setDoctorId(rs.getInt("doctor_id"));
        int svId = rs.getInt("service_id");
        a.setServiceId(rs.wasNull() ? null : svId);
        a.setAppointmentDate(rs.getDate("appointment_date"));
        a.setSlotId(rs.getInt("slot_id"));
        a.setSymptoms(rs.getString("symptoms"));
        int q = rs.getInt("queue_number");
        a.setQueueNumber(rs.wasNull() ? null : q);
        a.setStatus(rs.getString("status"));
        a.setCancelReason(rs.getString("cancel_reason"));
        a.setCreatedAt(rs.getTimestamp("created_at"));
        a.setPatientName(rs.getString("patient_name"));
        a.setPatientPhone(rs.getString("patient_phone"));
        a.setRelationship(rs.getString("relationship"));
        a.setPatientGender(rs.getString("patient_gender"));
        a.setPatientDob(rs.getDate("patient_dob"));
        a.setPatientMedicalHistory(rs.getString("patient_medical_history"));
        a.setDoctorName(rs.getString("doctor_name"));
        a.setSpecialtyName(rs.getString("specialty_name"));
        a.setRoomNumber(rs.getString("room_number"));
        a.setConsultationFee(rs.getLong("consultation_fee"));
        a.setServiceName(rs.getString("service_name"));
        a.setServiceFee(rs.getLong("service_fee"));
        a.setSlotLabel(rs.getString("slot_label"));
        a.setHasReview(rs.getInt("has_review") > 0);
        a.setHasRecord(rs.getInt("has_record") > 0);
        return a;
    }
}
