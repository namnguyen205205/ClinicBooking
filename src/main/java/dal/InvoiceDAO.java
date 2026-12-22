package dal;

import model.Invoice;

import java.sql.*;
import java.util.*;

public class InvoiceDAO {

    public Invoice getByAppointmentId(int appointmentId) {
        String sql = """
            SELECT inv.*, a.booking_code, a.appointment_date,
                   p.full_name AS patient_name, du.full_name AS doctor_name, s.name AS specialty_name
            FROM invoices inv
            JOIN appointments a ON inv.appointment_id = a.id
            JOIN patient_profiles p ON a.patient_profile_id = p.id
            JOIN doctors d ON a.doctor_id = d.id
            JOIN users du ON d.user_id = du.id
            JOIN specialties s ON d.specialty_id = s.id
            WHERE inv.appointment_id = ?
            """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, appointmentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Invoice> getAll() {
        List<Invoice> list = new ArrayList<>();
        String sql = """
            SELECT inv.*, a.booking_code, a.appointment_date,
                   p.full_name AS patient_name, du.full_name AS doctor_name, s.name AS specialty_name
            FROM invoices inv
            JOIN appointments a ON inv.appointment_id = a.id
            JOIN patient_profiles p ON a.patient_profile_id = p.id
            JOIN doctors d ON a.doctor_id = d.id
            JOIN users du ON d.user_id = du.id
            JOIN specialties s ON d.specialty_id = s.id
            ORDER BY FIELD(inv.payment_status, 'UNPAID', 'PAID'), inv.id DESC
            """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    private Invoice mapRow(ResultSet rs) throws SQLException {
        Invoice inv = new Invoice();
        inv.setId(rs.getInt("id"));
        inv.setAppointmentId(rs.getInt("appointment_id"));
        inv.setBookingCode(rs.getString("booking_code"));
        inv.setAppointmentDate(rs.getDate("appointment_date"));
        inv.setPatientName(rs.getString("patient_name"));
        inv.setDoctorName(rs.getString("doctor_name"));
        inv.setSpecialtyName(rs.getString("specialty_name"));
        inv.setConsultationFee(rs.getLong("consultation_fee"));
        inv.setServiceFee(rs.getLong("service_fee"));
        inv.setMedicineFee(rs.getLong("medicine_fee"));
        inv.setTotalAmount(rs.getLong("total_amount"));
        inv.setPaymentMethod(rs.getString("payment_method"));
        inv.setPaymentStatus(rs.getString("payment_status"));
        inv.setPaidAt(rs.getTimestamp("paid_at"));
        return inv;
    }

    public boolean markPaid(int invoiceId, String paymentMethod) {
        if (!java.util.Set.of("CASH", "VIETQR").contains(paymentMethod == null ? "" : paymentMethod)) return false;
        String sql = "UPDATE invoices SET payment_status = 'PAID', payment_method = ?, paid_at = NOW() WHERE id = ? AND payment_status = 'UNPAID'";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, paymentMethod);
            ps.setInt(2, invoiceId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public Map<String, Object> getDashboardSummary() {
        Map<String, Object> map = new HashMap<>();
        try (Connection conn = DBContext.getConnection()) {
            map.put("totalPatients", queryLong(conn, "SELECT COUNT(*) FROM users WHERE role = 'PATIENT'"));
            map.put("totalDoctors", queryLong(conn, "SELECT COUNT(*) FROM doctors"));
            map.put("totalAppointments", queryLong(conn, "SELECT COUNT(*) FROM appointments"));
            map.put("completedAppointments", queryLong(conn, "SELECT COUNT(*) FROM appointments WHERE status = 'COMPLETED'"));
            map.put("totalRevenue", queryLong(conn, "SELECT COALESCE(SUM(total_amount), 0) FROM invoices WHERE payment_status = 'PAID'"));
        } catch (Exception e) {
            e.printStackTrace();
        }
        return map;
    }

    public Map<String, Long> getRevenueBySpecialty() {
        Map<String, Long> data = new LinkedHashMap<>();
        String sql = """
            SELECT s.name, COALESCE(SUM(inv.total_amount), 0) AS rev
            FROM specialties s
            LEFT JOIN doctors d ON d.specialty_id = s.id
            LEFT JOIN appointments a ON a.doctor_id = d.id
            LEFT JOIN invoices inv ON inv.appointment_id = a.id AND inv.payment_status = 'PAID'
            WHERE s.status = 1
            GROUP BY s.id, s.name
            ORDER BY rev DESC
            """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                data.put(rs.getString("name"), rs.getLong("rev"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return data;
    }

    public Map<String, Integer> getAppointmentCountByStatus() {
        Map<String, Integer> data = new LinkedHashMap<>();
        String sql = "SELECT status, COUNT(*) AS cnt FROM appointments GROUP BY status";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                data.put(rs.getString("status"), rs.getInt("cnt"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return data;
    }

    private long queryLong(Connection conn, String sql) throws SQLException {
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getLong(1) : 0;
        }
    }
}
