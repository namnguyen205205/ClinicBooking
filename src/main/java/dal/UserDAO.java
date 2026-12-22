package dal;

import model.User;
import util.PasswordUtil;

import java.sql.*;

public class UserDAO {

    public User login(String email, String rawPassword) {
        if (email == null || rawPassword == null) return null;
        String sql = "SELECT * FROM users WHERE email = ? AND status = 1";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email.strip().toLowerCase(java.util.Locale.ROOT));
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next() && PasswordUtil.verify(rawPassword, rs.getString("password_hash"))) {
                    if (PasswordUtil.isLegacy(rs.getString("password_hash"))) {
                        try (PreparedStatement upgrade = conn.prepareStatement(
                                "UPDATE users SET password_hash = ? WHERE id = ? AND password_hash = ?")) {
                            upgrade.setString(1, PasswordUtil.upgrade(rawPassword));
                            upgrade.setInt(2, rs.getInt("id"));
                            upgrade.setString(3, rs.getString("password_hash"));
                            upgrade.executeUpdate();
                        }
                    }
                    return mapRow(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean emailExists(String email) {
        String sql = "SELECT 1 FROM users WHERE email = ?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean registerPatient(String fullName, String email, String rawPassword, String phone) {
        String insertUser = "INSERT INTO users (full_name, email, password_hash, phone, role) VALUES (?, ?, ?, ?, 'PATIENT')";
        String insertProfile = "INSERT INTO patient_profiles (user_id, full_name, relationship, phone) VALUES (?, ?, 'SELF', ?)";
        try (Connection conn = DBContext.getConnection()) {
            conn.setAutoCommit(false);
            try (PreparedStatement psUser = conn.prepareStatement(insertUser, Statement.RETURN_GENERATED_KEYS)) {
                psUser.setString(1, fullName);
                psUser.setString(2, email);
                psUser.setString(3, PasswordUtil.hash(rawPassword));
                psUser.setString(4, phone);
                psUser.executeUpdate();

                try (ResultSet rs = psUser.getGeneratedKeys()) {
                    if (rs.next()) {
                        int userId = rs.getInt(1);
                        try (PreparedStatement psProf = conn.prepareStatement(insertProfile)) {
                            psProf.setInt(1, userId);
                            psProf.setString(2, fullName);
                            psProf.setString(3, phone);
                            psProf.executeUpdate();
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

    public String getEmailByUserId(int userId) {
        String sql = "SELECT email FROM users WHERE id = ?";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getString("email");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    private User mapRow(ResultSet rs) throws SQLException {
        User u = new User();
        u.setId(rs.getInt("id"));
        u.setFullName(rs.getString("full_name"));
        u.setEmail(rs.getString("email"));
        u.setPhone(rs.getString("phone"));
        u.setGender(rs.getString("gender"));
        u.setDob(rs.getDate("dob"));
        u.setAddress(rs.getString("address"));
        u.setAvatar(rs.getString("avatar"));
        u.setRole(rs.getString("role"));
        u.setStatus(rs.getBoolean("status"));
        return u;
    }
}
