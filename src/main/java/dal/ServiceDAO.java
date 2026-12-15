package dal;

import model.Service;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ServiceDAO {

    public List<Service> getAllActive() {
        List<Service> list = new ArrayList<>();
        String sql = """
            SELECT sv.*, s.name AS specialty_name
            FROM services sv
            JOIN specialties s ON sv.specialty_id = s.id
            WHERE sv.status = 1
            ORDER BY s.name, sv.name
            """;
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Service sv = new Service();
                sv.setId(rs.getInt("id"));
                sv.setSpecialtyId(rs.getInt("specialty_id"));
                sv.setSpecialtyName(rs.getString("specialty_name"));
                sv.setName(rs.getString("name"));
                sv.setPrice(rs.getLong("price"));
                sv.setDurationMinutes(rs.getInt("duration_minutes"));
                sv.setDescription(rs.getString("description"));
                sv.setStatus(rs.getBoolean("status"));
                list.add(sv);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}
