package listener;

import dal.DBContext;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.annotation.WebListener;
import util.EmailUtil;

import java.sql.*;
import java.util.concurrent.*;

@WebListener
public class ReminderSchedulerListener implements ServletContextListener {
    private ScheduledExecutorService scheduler;

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        sce.getServletContext().setAttribute("demoMode", "true".equalsIgnoreCase(System.getenv("CLINIC_DEMO_MODE")));
        if (!EmailUtil.isConfigured()) return;
        scheduler = Executors.newSingleThreadScheduledExecutor();
        // Chay sau 2 phut khoi dong, lap lai moi 60 phut de nhac lich ngay mai
        scheduler.scheduleAtFixedRate(this::sendTomorrowReminders, 2, 60, TimeUnit.MINUTES);
    }

    private void sendTomorrowReminders() {
        String selectSql = """
            SELECT a.id, a.booking_code, a.appointment_date,
                   u.email, p.full_name AS patient_name,
                   du.full_name AS doctor_name,
                   TIME_FORMAT(ts.start_time, '%H:%i') AS start_t
            FROM appointments a
            JOIN users u ON a.patient_id = u.id
            JOIN patient_profiles p ON a.patient_profile_id = p.id
            JOIN doctors d ON a.doctor_id = d.id
            JOIN users du ON d.user_id = du.id
            JOIN time_slots ts ON a.slot_id = ts.id
            WHERE a.appointment_date = CURDATE() + INTERVAL 1 DAY
              AND a.status = 'CONFIRMED'
              AND a.reminded = 0
            """;
        String updateSql = "UPDATE appointments SET reminded = 1 WHERE id = ?";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(selectSql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                int id = rs.getInt("id");
                String html = String.format("""
                    <h3>Nhắc lịch khám ngày mai - ClinicCare</h3>
                    <p>Xin chào <b>%s</b>, bạn có lịch hẹn khám vào ngày mai:</p>
                    <ul>
                        <li>Mã đặt lịch: <b>%s</b></li>
                        <li>Bác sĩ: <b>%s</b></li>
                        <li>Thời gian: <b>%s ngày %s</b></li>
                    </ul>
                    <p>Vui lòng mang mã QR đến quầy lễ tân trước 15 phút để check-in.</p>
                    """,
                    EmailUtil.escapeHtml(rs.getString("patient_name")),
                    rs.getString("booking_code"),
                    EmailUtil.escapeHtml(rs.getString("doctor_name")),
                    rs.getString("start_t"),
                    rs.getDate("appointment_date")
                );
                if (!EmailUtil.sendHtmlEmail(rs.getString("email"), "[ClinicCare] Nhắc lịch khám ngày mai", html)) continue;
                try (PreparedStatement ups = conn.prepareStatement(updateSql)) {
                    ups.setInt(1, id);
                    ups.executeUpdate();
                }
            }
        } catch (Exception e) {
            System.err.println("[ReminderSchedulerListener] " + e.getMessage());
        }
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        EmailUtil.shutdown();
        if (scheduler != null) {
            scheduler.shutdownNow();
        }
    }
}
