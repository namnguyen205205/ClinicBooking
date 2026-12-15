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
            resp.getWriter().write("[]");
            return;
        }

        String sql = """
            SELECT ts.id,
                   TIME_FORMAT(ts.start_time, '%H:%i') AS start_t,
                   TIME_FORMAT(ts.end_time, '%H:%i') AS end_t,
                   ts.shift,
                   CASE WHEN a.id IS NOT NULL THEN 1 ELSE 0 END AS booked
            FROM time_slots ts
            LEFT JOIN appointments a
                   ON a.slot_id = ts.id
                  AND a.doctor_id = ?
                  AND a.appointment_date = ?
                  AND a.status IN ('PENDING', 'CONFIRMED', 'CHECKED_IN')
            ORDER BY ts.start_time
            """;

        List<Map<String, Object>> slots = new ArrayList<>();
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, Integer.parseInt(doctorIdStr));
            ps.setDate(2, java.sql.Date.valueOf(dateStr));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> item = new LinkedHashMap<>();
                    item.put("id", rs.getInt("id"));
                    item.put("label", rs.getString("start_t") + " - " + rs.getString("end_t"));
                    item.put("shift", rs.getString("shift"));
                    item.put("booked", rs.getInt("booked") == 1);
                    slots.add(item);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        resp.getWriter().write(gson.toJson(slots));
    }
}
