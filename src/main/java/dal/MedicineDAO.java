package dal;

import model.Medicine;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class MedicineDAO {

    public List<Medicine> getAllActive() {
        List<Medicine> list = new ArrayList<>();
        String sql = "SELECT * FROM medicines WHERE status = 1 ORDER BY name";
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

    public boolean create(Medicine m) {
        String sql = "INSERT INTO medicines (code, name, unit, unit_price, stock_quantity, description) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, m.getCode());
            ps.setString(2, m.getName());
            ps.setString(3, m.getUnit());
            ps.setLong(4, m.getUnitPrice());
            ps.setInt(5, m.getStockQuantity());
            ps.setString(6, m.getDescription());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateStockAndPrice(int id, long unitPrice, int stockQuantity) {
        String sql = "UPDATE medicines SET unit_price = ?, stock_quantity = ? WHERE id = ?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, unitPrice);
            ps.setInt(2, stockQuantity);
            ps.setInt(3, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean delete(int id) {
        String sql = "UPDATE medicines SET status = 0 WHERE id = ?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    private Medicine mapRow(ResultSet rs) throws SQLException {
        Medicine m = new Medicine();
        m.setId(rs.getInt("id"));
        m.setCode(rs.getString("code"));
        m.setName(rs.getString("name"));
        m.setUnit(rs.getString("unit"));
        m.setUnitPrice(rs.getLong("unit_price"));
        m.setStockQuantity(rs.getInt("stock_quantity"));
        m.setDescription(rs.getString("description"));
        m.setStatus(rs.getBoolean("status"));
        return m;
    }
}
