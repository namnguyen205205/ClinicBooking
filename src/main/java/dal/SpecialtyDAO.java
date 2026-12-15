package dal;

import model.Specialty;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class SpecialtyDAO {

    public List<Specialty> getAllActive() {
        List<Specialty> list = new ArrayList<>();
        String sql = """
            SELECT s.*, COUNT(d.id) AS doctor_count
            FROM specialties s
            LEFT JOIN doctors d ON d.specialty_id = s.id
            WHERE s.status = 1
            GROUP BY s.id
            ORDER BY s.name
            """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Specialty s = new Specialty();
                s.setId(rs.getInt("id"));
                s.setName(rs.getString("name"));
                s.setDescription(rs.getString("description"));
                s.setImage(rs.getString("image"));
                s.setStatus(rs.getBoolean("status"));
                s.setDoctorCount(rs.getInt("doctor_count"));
                list.add(s);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean create(String name, String description) {
        String sql = "INSERT INTO specialties (name, description) VALUES (?, ?)";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.setString(2, description);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean update(int id, String name, String description) {
        String sql = "UPDATE specialties SET name = ?, description = ? WHERE id = ?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, name);
            ps.setString(2, description);
            ps.setInt(3, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean delete(int id) {
        String sql = "UPDATE specialties SET status = 0 WHERE id = ?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
}
