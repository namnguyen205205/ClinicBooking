package dal;

import model.PatientProfile;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PatientProfileDAO {

    public List<PatientProfile> getByUserId(int userId) {
        List<PatientProfile> list = new ArrayList<>();
        String sql = "SELECT * FROM patient_profiles WHERE user_id = ? ORDER BY FIELD(relationship, 'SELF') DESC, id ASC";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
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

    public PatientProfile getByIdAndUser(int profileId, int userId) {
        String sql = "SELECT * FROM patient_profiles WHERE id = ? AND user_id = ?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, profileId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return mapRow(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean create(PatientProfile p) {
        String sql = "INSERT INTO patient_profiles (user_id, full_name, relationship, gender, dob, phone, id_card, medical_history) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, p.getUserId());
            ps.setString(2, p.getFullName());
            ps.setString(3, p.getRelationship());
            ps.setString(4, p.getGender());
            ps.setDate(5, p.getDob());
            ps.setString(6, p.getPhone());
            ps.setString(7, p.getIdCard());
            ps.setString(8, p.getMedicalHistory());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean delete(int id, int userId) {
        String sql = "DELETE FROM patient_profiles WHERE id = ? AND user_id = ? AND relationship <> 'SELF'";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    private PatientProfile mapRow(ResultSet rs) throws SQLException {
        PatientProfile p = new PatientProfile();
        p.setId(rs.getInt("id"));
        p.setUserId(rs.getInt("user_id"));
        p.setFullName(rs.getString("full_name"));
        p.setRelationship(rs.getString("relationship"));
        p.setGender(rs.getString("gender"));
        p.setDob(rs.getDate("dob"));
        p.setPhone(rs.getString("phone"));
        p.setIdCard(rs.getString("id_card"));
        p.setMedicalHistory(rs.getString("medical_history"));
        return p;
    }
}
