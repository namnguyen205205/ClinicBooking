package dal;

import model.Review;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ReviewDAO {

    public List<Review> getByDoctorId(int doctorId) {
        List<Review> list = new ArrayList<>();
        String sql = """
            SELECT r.*, u.full_name AS patient_name
            FROM reviews r
            JOIN users u ON r.patient_id = u.id
            WHERE r.doctor_id = ?
            ORDER BY r.created_at DESC
            """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Review r = new Review();
                    r.setId(rs.getInt("id"));
                    r.setAppointmentId(rs.getInt("appointment_id"));
                    r.setPatientId(rs.getInt("patient_id"));
                    r.setDoctorId(rs.getInt("doctor_id"));
                    r.setPatientName(rs.getString("patient_name"));
                    r.setRating(rs.getInt("rating"));
                    r.setComment(rs.getString("comment"));
                    r.setCreatedAt(rs.getTimestamp("created_at"));
                    list.add(r);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean createForCompletedAppointment(int appointmentId, int patientId, int rating, String comment) {
        String checkSql = "SELECT doctor_id FROM appointments WHERE id = ? AND patient_id = ? AND status = 'COMPLETED'";
        String insertSql = "INSERT INTO reviews (appointment_id, patient_id, doctor_id, rating, comment) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement cps = conn.prepareStatement(checkSql)) {
            cps.setInt(1, appointmentId);
            cps.setInt(2, patientId);
            try (ResultSet rs = cps.executeQuery()) {
                if (!rs.next()) return false;
                int doctorId = rs.getInt("doctor_id");
                try (PreparedStatement ips = conn.prepareStatement(insertSql)) {
                    ips.setInt(1, appointmentId);
                    ips.setInt(2, patientId);
                    ips.setInt(3, doctorId);
                    ips.setInt(4, rating);
                    ips.setString(5, comment);
                    return ips.executeUpdate() > 0;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
}
