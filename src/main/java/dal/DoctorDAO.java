package dal;

import model.Doctor;
import util.PasswordUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class DoctorDAO {

    private static final String BASE_SELECT = """
        SELECT d.*, u.full_name, u.email, u.phone, s.name AS specialty_name,
               COALESCE(AVG(r.rating), 0) AS avg_rating,
               COUNT(r.id) AS review_count
        FROM doctors d
        JOIN users u ON d.user_id = u.id
        JOIN specialties s ON d.specialty_id = s.id
        LEFT JOIN reviews r ON r.doctor_id = d.id
        WHERE u.status = 1
        """;

    public List<Doctor> search(String keyword, Integer specialtyId, Long maxFee, int page, int pageSize) {
        List<Doctor> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(BASE_SELECT);
        List<Object> params = new ArrayList<>();

        if (keyword != null && !keyword.isBlank()) {
            sql.append(" AND (u.full_name LIKE ? OR d.degree LIKE ? OR s.name LIKE ?) ");
            String kw = "%" + keyword.trim() + "%";
            params.add(kw);
            params.add(kw);
            params.add(kw);
        }
        if (specialtyId != null && specialtyId > 0) {
            sql.append(" AND d.specialty_id = ? ");
            params.add(specialtyId);
        }
        if (maxFee != null && maxFee > 0) {
            sql.append(" AND d.consultation_fee <= ? ");
            params.add(maxFee);
        }

        sql.append(" GROUP BY d.id ORDER BY avg_rating DESC, d.experience_years DESC LIMIT ? OFFSET ? ");
        params.add(pageSize);
        params.add((page - 1) * pageSize);

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public int countSearch(String keyword, Integer specialtyId, Long maxFee) {
        StringBuilder sql = new StringBuilder("""
            SELECT COUNT(*) FROM doctors d
            JOIN users u ON d.user_id = u.id
            JOIN specialties s ON d.specialty_id = s.id
            WHERE u.status = 1
            """);
        List<Object> params = new ArrayList<>();
        if (keyword != null && !keyword.isBlank()) {
            sql.append(" AND (u.full_name LIKE ? OR d.degree LIKE ? OR s.name LIKE ?) ");
            String kw = "%" + keyword.trim() + "%";
            params.add(kw);
            params.add(kw);
            params.add(kw);
        }
        if (specialtyId != null && specialtyId > 0) {
            sql.append(" AND d.specialty_id = ? ");
            params.add(specialtyId);
        }
        if (maxFee != null && maxFee > 0) {
            sql.append(" AND d.consultation_fee <= ? ");
            params.add(maxFee);
        }
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public List<Doctor> getAll() {
        return search(null, null, null, 1, 100);
    }

    public Doctor getById(int doctorId) {
        String sql = BASE_SELECT + " AND d.id = ? GROUP BY d.id";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public Doctor getByUserId(int userId) {
        String sql = BASE_SELECT + " AND d.user_id = ? GROUP BY d.id";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean createDoctorAccount(String fullName, String email, String rawPassword, String phone,
                                       int specialtyId, String degree, int expYears, long fee,
                                       String roomNumber, String bio) {
        String insertUser = "INSERT INTO users (full_name, email, password_hash, phone, role) VALUES (?, ?, ?, ?, 'DOCTOR')";
        String insertDoc = "INSERT INTO doctors (user_id, specialty_id, degree, experience_years, consultation_fee, room_number, bio) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBContext.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement psU = conn.prepareStatement(insertUser, Statement.RETURN_GENERATED_KEYS)) {
                psU.setString(1, fullName);
                psU.setString(2, email);
                psU.setString(3, PasswordUtil.sha256(rawPassword));
                psU.setString(4, phone);
                psU.executeUpdate();
                try (ResultSet rs = psU.getGeneratedKeys()) {
                    if (rs.next()) {
                        int userId = rs.getInt(1);
                        try (PreparedStatement psD = conn.prepareStatement(insertDoc)) {
                            psD.setInt(1, userId);
                            psD.setInt(2, specialtyId);
                            psD.setString(3, degree);
                            psD.setInt(4, expYears);
                            psD.setLong(5, fee);
                            psD.setString(6, roomNumber);
                            psD.setString(7, bio);
                            psD.executeUpdate();
                        }
                    }
                }
                conn.commit();
                return true;
            } catch (Exception e) {
                conn.rollback();
                e.printStackTrace();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean deactivateDoctor(int doctorId) {
        String sql = "UPDATE users u JOIN doctors d ON d.user_id = u.id SET u.status = 0 WHERE d.id = ?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    private Doctor mapRow(ResultSet rs) throws SQLException {
        Doctor d = new Doctor();
        d.setId(rs.getInt("id"));
        d.setUserId(rs.getInt("user_id"));
        d.setSpecialtyId(rs.getInt("specialty_id"));
        d.setFullName(rs.getString("full_name"));
        d.setEmail(rs.getString("email"));
        d.setPhone(rs.getString("phone"));
        d.setSpecialtyName(rs.getString("specialty_name"));
        d.setDegree(rs.getString("degree"));
        d.setExperienceYears(rs.getInt("experience_years"));
        d.setConsultationFee(rs.getLong("consultation_fee"));
        d.setRoomNumber(rs.getString("room_number"));
        d.setBio(rs.getString("bio"));
        d.setAvgRating(Math.round(rs.getDouble("avg_rating") * 10.0) / 10.0);
        d.setReviewCount(rs.getInt("review_count"));
        return d;
    }
}
