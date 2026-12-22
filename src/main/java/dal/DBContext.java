package dal;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBContext {
    private static String setting(String name, String fallback) {
        String value = System.getProperty(name);
        if (value == null) value = System.getenv(name);
        return value == null ? fallback : value;
    }

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("Khong tim thay MySQL JDBC Driver", e);
        }
    }

    public static Connection getConnection() throws SQLException {
        String url = setting("CLINIC_DB_URL", "jdbc:mysql://localhost:3306/clinic_booking?serverTimezone=Asia/Ho_Chi_Minh&characterEncoding=UTF-8&connectTimeout=5000&socketTimeout=15000");
        String password = setting("CLINIC_DB_PASSWORD", null);
        if (password == null) throw new SQLException("Chưa cấu hình CLINIC_DB_PASSWORD trong biến môi trường hoặc VM arguments.");
        return DriverManager.getConnection(url, setting("CLINIC_DB_USER", "root"), password);
    }

    public static void main(String[] args) {
        try (Connection conn = getConnection()) {
            System.out.println("KET NOI MYSQL THANH CONG: " + conn.getCatalog());
        } catch (Exception e) {
            System.err.println("KET NOI THAT BAI! Kiem tra lai MySQL Server va mat khau trong DBContext.java");
            e.printStackTrace();
        }
    }
}
