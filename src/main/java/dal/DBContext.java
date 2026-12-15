package dal;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBContext {
    private static final String URL =
        "jdbc:mysql://localhost:3306/clinic_booking?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Ho_Chi_Minh&characterEncoding=UTF-8";
    private static final String USER = "root";
    // Doi mat khau MySQL dung voi may cua ban (XAMPP mac dinh de "")
    private static final String PASS = "123456";

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("Khong tim thay MySQL JDBC Driver", e);
        }
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASS);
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
