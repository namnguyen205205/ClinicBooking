package dal;

import model.MedicalRecord;
import model.PrescriptionItem;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class MedicalRecordDAO {

    public MedicalRecord getByAppointmentId(int appointmentId) {
        String recSql = "SELECT * FROM medical_records WHERE appointment_id = ?";
        String itemSql = """
            SELECT pi.*, m.code AS med_code, m.name AS med_name, m.unit
            FROM prescription_items pi
            JOIN medicines m ON pi.medicine_id = m.id
            WHERE pi.medical_record_id = ?
            """;

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(recSql)) {
            ps.setInt(1, appointmentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return null;

                MedicalRecord mr = new MedicalRecord();
                mr.setId(rs.getInt("id"));
                mr.setAppointmentId(rs.getInt("appointment_id"));
                mr.setDiagnosis(rs.getString("diagnosis"));
                mr.setDoctorNotes(rs.getString("doctor_notes"));
                mr.setReExamDate(rs.getDate("re_exam_date"));
                mr.setCreatedAt(rs.getTimestamp("created_at"));

                List<PrescriptionItem> items = new ArrayList<>();
                try (PreparedStatement ips = conn.prepareStatement(itemSql)) {
                    ips.setInt(1, mr.getId());
                    try (ResultSet irs = ips.executeQuery()) {
                        while (irs.next()) {
                            PrescriptionItem item = new PrescriptionItem();
                            item.setId(irs.getInt("id"));
                            item.setMedicalRecordId(irs.getInt("medical_record_id"));
                            item.setMedicineId(irs.getInt("medicine_id"));
                            item.setMedicineCode(irs.getString("med_code"));
                            item.setMedicineName(irs.getString("med_name"));
                            item.setUnit(irs.getString("unit"));
                            item.setQuantity(irs.getInt("quantity"));
                            item.setDosage(irs.getString("dosage"));
                            item.setUnitPrice(irs.getLong("unit_price"));
                            items.add(item);
                        }
                    }
                }
                mr.setItems(items);
                return mr;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    // Luu benh an + ke don tu kho thuoc + tru ton kho + tao hoa don + hoan tat lich hen trong 1 Transaction
    public boolean completeExamAndCreateInvoice(int appointmentId, String diagnosis, String doctorNotes,
                                                java.sql.Date reExamDate, List<PrescriptionItem> items) {
        util.Validation.text(diagnosis, "Chẩn đoán", 4000);
        util.Validation.optional(doctorNotes, "Lời dặn", 4000);
        if (reExamDate != null && !reExamDate.toLocalDate().isAfter(util.Validation.today())) return false;
        if (items != null) {
            if (items.size() > 50) return false;
            java.util.Set<Integer> seen = new java.util.HashSet<>();
            for (PrescriptionItem item : items) {
                if (item == null || item.getMedicineId() <= 0 || item.getQuantity() <= 0
                        || item.getQuantity() > 10000 || !seen.add(item.getMedicineId())) return false;
                util.Validation.text(item.getDosage(), "Cách dùng", 255);
            }
            items = new ArrayList<>(items);
            items.sort(java.util.Comparator.comparingInt(PrescriptionItem::getMedicineId));
        }
        String insertRecord = "INSERT INTO medical_records (appointment_id, diagnosis, doctor_notes, re_exam_date) VALUES (?, ?, ?, ?)";
        String getMedSql = "SELECT unit_price, stock_quantity FROM medicines WHERE id = ? AND status = 1 FOR UPDATE";
        String deductStock = "UPDATE medicines SET stock_quantity = stock_quantity - ? WHERE id = ?";
        String insertItem = "INSERT INTO prescription_items (medical_record_id, medicine_id, quantity, dosage, unit_price) VALUES (?, ?, ?, ?, ?)";
        String feeSql = """
            SELECT d.consultation_fee, COALESCE(sv.price, 0) AS service_fee
            FROM appointments a
            JOIN doctors d ON a.doctor_id = d.id
            LEFT JOIN services sv ON a.service_id = sv.id
            WHERE a.id = ?
            """;
        String insertInvoice = """
            INSERT INTO invoices (appointment_id, consultation_fee, service_fee, medicine_fee, total_amount, payment_status)
            VALUES (?, ?, ?, ?, ?, 'UNPAID')
            """;
        String updateAppt = "UPDATE appointments SET status = 'COMPLETED' WHERE id = ?";

        try (Connection conn = DBContext.getConnection()) {
            conn.setAutoCommit(false);
            try {
                try (PreparedStatement lock = conn.prepareStatement("SELECT status FROM appointments WHERE id = ? FOR UPDATE")) {
                    lock.setInt(1, appointmentId);
                    try (ResultSet rs = lock.executeQuery()) {
                        if (!rs.next() || !"CHECKED_IN".equals(rs.getString(1))) { conn.rollback(); return false; }
                    }
                }
                int recordId;
                try (PreparedStatement ps = conn.prepareStatement(insertRecord, Statement.RETURN_GENERATED_KEYS)) {
                    ps.setInt(1, appointmentId);
                    ps.setString(2, diagnosis);
                    ps.setString(3, doctorNotes);
                    if (reExamDate != null) {
                        ps.setDate(4, reExamDate);
                    } else {
                        ps.setNull(4, Types.DATE);
                    }
                    ps.executeUpdate();
                    try (ResultSet rs = ps.getGeneratedKeys()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return false;
                        }
                        recordId = rs.getInt(1);
                    }
                }

                long medicineFee = 0;
                if (items != null) {
                    for (PrescriptionItem it : items) {
                        long unitPrice;
                        try (PreparedStatement mps = conn.prepareStatement(getMedSql)) {
                            mps.setInt(1, it.getMedicineId());
                            try (ResultSet mrs = mps.executeQuery()) {
                                if (!mrs.next() || mrs.getInt("stock_quantity") < it.getQuantity()) {
                                    conn.rollback();
                                    return false;
                                }
                                unitPrice = mrs.getLong("unit_price");
                            }
                        }
                        try (PreparedStatement dps = conn.prepareStatement(deductStock)) {
                            dps.setInt(1, it.getQuantity());
                            dps.setInt(2, it.getMedicineId());
                            dps.executeUpdate();
                        }
                        try (PreparedStatement ips = conn.prepareStatement(insertItem)) {
                            ips.setInt(1, recordId);
                            ips.setInt(2, it.getMedicineId());
                            ips.setInt(3, it.getQuantity());
                            ips.setString(4, it.getDosage());
                            ips.setLong(5, unitPrice);
                            ips.executeUpdate();
                        }
                        medicineFee = Math.addExact(medicineFee, Math.multiplyExact(unitPrice, it.getQuantity()));
                    }
                }

                long consultFee = 0;
                long serviceFee = 0;
                try (PreparedStatement fps = conn.prepareStatement(feeSql)) {
                    fps.setInt(1, appointmentId);
                    try (ResultSet frs = fps.executeQuery()) {
                        if (frs.next()) {
                            consultFee = frs.getLong("consultation_fee");
                            serviceFee = frs.getLong("service_fee");
                        }
                    }
                }
                long totalAmount = Math.addExact(Math.addExact(consultFee, serviceFee), medicineFee);
                if (totalAmount > 999999999999L) { conn.rollback(); return false; }

                try (PreparedStatement invPs = conn.prepareStatement(insertInvoice)) {
                    invPs.setInt(1, appointmentId);
                    invPs.setLong(2, consultFee);
                    invPs.setLong(3, serviceFee);
                    invPs.setLong(4, medicineFee);
                    invPs.setLong(5, totalAmount);
                    invPs.executeUpdate();
                }

                try (PreparedStatement aps = conn.prepareStatement(updateAppt)) {
                    aps.setInt(1, appointmentId);
                    aps.executeUpdate();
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
}
