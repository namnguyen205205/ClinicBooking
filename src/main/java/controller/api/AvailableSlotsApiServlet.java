package controller.api;

import com.google.gson.Gson;
import dal.DBContext;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/api/available-slots")
public class AvailableSlotsApiServlet extends HttpServlet {
    private final Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        resp.setContentType("application/json;charset=UTF-8");
        String doctorIdStr = req.getParameter("doctorId");
        String dateStr = req.getParameter("date");

        if (doctorIdStr == null || dateStr == null || doctorIdStr.isBlank() || dateStr.isBlank()) {
            resp.setStatus(400);
            resp.getWriter().write("{\"error\":\"Cần chọn bác sĩ và ngày khám.\"}");
            return;
        }
        int doctorId;
        java.sql.Date date;
        try {
            doctorId = util.Validation.positive(doctorIdStr);
            date = java.sql.Date.valueOf(util.Validation.bookingDate(dateStr));
        } catch (IllegalArgumentException e) {
            resp.setStatus(400);
            resp.getWriter().write(gson.toJson(Map.of("error", "Bác sĩ hoặc ngày khám không hợp lệ.")));
            return;
        }

        String sql = """
            SELECT ts.id,
                   TIME_FORMAT(ts.start_time, '%H:%i') AS start_t,
                   TIME_FORMAT(ts.end_time, '%H:%i') AS end_t,
                   ts.shift,
                   ts.start_time,
                   CASE WHEN a.id IS NOT NULL THEN 1 ELSE 0 END AS booked
            FROM time_slots ts
            JOIN doctors d ON d.id = ?
            JOIN users u ON u.id = d.user_id AND u.status = 1
            JOIN specialties sp ON sp.id = d.specialty_id AND sp.status = 1
            LEFT JOIN doctor_schedules ds ON ds.doctor_id = d.id AND ds.work_date = ?
            LEFT JOIN appointments a
                   ON a.slot_id = ts.id
                  AND a.doctor_id = d.id
                  AND a.appointment_date = ?
                  AND a.status <> 'CANCELLED'
            WHERE ds.id IS NULL OR (ds.status = 1 AND (ds.shift = 'FULL_DAY' OR ds.shift = ts.shift))
            ORDER BY ts.start_time
            """;

        List<Map<String, Object>> slots = new ArrayList<>();
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, doctorId);
            ps.setDate(2, date);
            ps.setDate(3, date);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> item = new LinkedHashMap<>();
                    item.put("id", rs.getInt("id"));
                    item.put("label", rs.getString("start_t") + " - " + rs.getString("end_t"));
                    item.put("shift", rs.getString("shift"));
                    boolean expired = !date.toLocalDate().atTime(rs.getTime("start_time").toLocalTime())
                            .isAfter(java.time.LocalDateTime.now(util.Validation.CLINIC_ZONE));
                    item.put("booked", rs.getInt("booked") == 1 || expired);
                    item.put("expired", expired);
                    slots.add(item);
                }
            }
        } catch (Exception e) {
            getServletContext().log("Không tải được khung giờ", e);
            resp.setStatus(503);
            resp.getWriter().write(gson.toJson(Map.of("error", "Chưa kết nối được dữ liệu lịch khám. Vui lòng thử lại.")));
            return;
        }
        resp.getWriter().write(gson.toJson(slots));
    }
}
