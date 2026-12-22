package util;

import com.lowagie.text.*;
import com.lowagie.text.pdf.*;
import model.Appointment;
import model.MedicalRecord;
import model.PrescriptionItem;

import java.awt.Color;
import java.io.File;
import java.io.OutputStream;
import java.text.NumberFormat;
import java.util.Locale;

public class PdfPrescriptionUtil {

    public static void writePrescriptionPdf(OutputStream out, Appointment appt, MedicalRecord record) throws Exception {
        Document doc = new Document(PageSize.A4, 42, 42, 38, 40);
        PdfWriter.getInstance(doc, out);
        doc.open();

        BaseFont bf = loadUnicodeFont();
        Font clinicFont = new Font(bf, 13, Font.BOLD, new Color(20, 50, 71));
        Font addrFont = new Font(bf, 9, Font.NORMAL, new Color(90, 103, 119));
        Font titleFont = new Font(bf, 16, Font.BOLD, new Color(20, 50, 71));
        Font sectionFont = new Font(bf, 11, Font.BOLD, new Color(26, 86, 120));
        Font boldFont = new Font(bf, 10.5f, Font.BOLD);
        Font normalFont = new Font(bf, 10.5f, Font.NORMAL);
        Font smallFont = new Font(bf, 9, Font.ITALIC, Color.GRAY);

        doc.add(new Paragraph("PHÒNG KHÁM ĐA KHOA MINH TÂM", clinicFont));
        Paragraph addr = new Paragraph("Địa chỉ: 128 Nguyễn Thị Minh Khai, Quận 3, TP.HCM  |  ĐT: (028) 3822 6868", addrFont);
        addr.setSpacingAfter(14);
        doc.add(addr);

        Paragraph title = new Paragraph("PHIẾU KẾT QUẢ KHÁM & ĐƠN THUỐC", titleFont);
        title.setAlignment(Element.ALIGN_CENTER);
        title.setSpacingAfter(14);
        doc.add(title);

        PdfPTable infoTable = new PdfPTable(2);
        infoTable.setWidthPercentage(100);
        infoTable.setSpacingAfter(10);
        addInfoCell(infoTable, "Mã hồ sơ: " + appt.getBookingCode(), boldFont);
        addInfoCell(infoTable, "Ngày khám: " + appt.getAppointmentDate() + " (" + appt.getSlotLabel() + ")", normalFont);
        addInfoCell(infoTable, "Họ tên người bệnh: " + appt.getPatientName() + " (" + appt.getPatientGenderLabel() + ")", boldFont);
        addInfoCell(infoTable, "Điện thoại: " + (appt.getPatientPhone() != null ? appt.getPatientPhone() : "-"), normalFont);
        addInfoCell(infoTable, "Bác sĩ khám: " + appt.getDoctorName(), normalFont);
        addInfoCell(infoTable, "Chuyên khoa / Phòng: " + appt.getSpecialtyName() + " - " + appt.getRoomNumber(), normalFont);
        doc.add(infoTable);

        doc.add(new Paragraph("1. Chẩn đoán: " + record.getDiagnosis(), boldFont));
        if (record.getDoctorNotes() != null && !record.getDoctorNotes().isBlank()) {
            Paragraph notes = new Paragraph("Lời dặn & Hướng dẫn điều trị: " + record.getDoctorNotes(), normalFont);
            notes.setSpacingBefore(4);
            doc.add(notes);
        }
        if (record.getReExamDate() != null) {
            Paragraph reExam = new Paragraph("Ngày hẹn tái khám: " + record.getReExamDate(), boldFont);
            reExam.setSpacingBefore(4);
            doc.add(reExam);
        }

        Paragraph rxTitle = new Paragraph("2. Chỉ định thuốc điều trị", sectionFont);
        rxTitle.setSpacingBefore(14);
        rxTitle.setSpacingAfter(8);
        doc.add(rxTitle);

        if (record.getItems() == null || record.getItems().isEmpty()) {
            doc.add(new Paragraph("Không chỉ định thuốc (theo dõi theo hướng dẫn của bác sĩ).", normalFont));
        } else {
            NumberFormat vnFormat = NumberFormat.getInstance(new Locale("vi", "VN"));
            PdfPTable table = new PdfPTable(new float[]{0.9f, 3.6f, 1.1f, 1.0f, 3.6f, 1.8f});
            table.setWidthPercentage(100);
            String[] headers = {"STT", "Tên thuốc", "ĐVT", "SL", "Cách dùng", "Thành tiền"};
            for (String h : headers) {
                PdfPCell cell = new PdfPCell(new Phrase(h, boldFont));
                cell.setBackgroundColor(new Color(238, 245, 249));
                cell.setPadding(6);
                table.addCell(cell);
            }

            long totalMed = 0;
            int idx = 1;
            for (PrescriptionItem item : record.getItems()) {
                table.addCell(makeCell(String.valueOf(idx++), normalFont));
                table.addCell(makeCell(item.getMedicineName(), boldFont));
                table.addCell(makeCell(item.getUnit(), normalFont));
                table.addCell(makeCell(String.valueOf(item.getQuantity()), normalFont));
                table.addCell(makeCell(item.getDosage(), normalFont));
                table.addCell(makeCell(vnFormat.format(item.getLineTotal()) + " đ", normalFont));
                totalMed += item.getLineTotal();
            }
            doc.add(table);

            Paragraph totalP = new Paragraph("Cộng tiền thuốc: " + vnFormat.format(totalMed) + " đ", boldFont);
            totalP.setAlignment(Element.ALIGN_RIGHT);
            totalP.setSpacingBefore(8);
            doc.add(totalP);
        }

        Paragraph sign = new Paragraph("\nBác sĩ khám bệnh\n(Ký và ghi rõ họ tên)\n\n\n" + appt.getDoctorName(), normalFont);
        sign.setAlignment(Element.ALIGN_RIGHT);
        sign.setSpacingBefore(18);
        doc.add(sign);

        Paragraph footer = new Paragraph("Khi tái khám vui lòng mang theo phiếu này.", smallFont);
        footer.setAlignment(Element.ALIGN_CENTER);
        footer.setSpacingBefore(22);
        doc.add(footer);

        doc.close();
    }

    private static void addInfoCell(PdfPTable table, String text, Font font) {
        PdfPCell cell = new PdfPCell(new Phrase(text, font));
        cell.setBorder(Rectangle.NO_BORDER);
        cell.setPaddingBottom(5);
        table.addCell(cell);
    }

    private static PdfPCell makeCell(String text, Font font) {
        PdfPCell cell = new PdfPCell(new Phrase(text != null ? text : "", font));
        cell.setPadding(5);
        return cell;
    }

    private static BaseFont loadUnicodeFont() throws Exception {
        String[] candidates = {
            "C:/Windows/Fonts/arial.ttf",
            "C:/Windows/Fonts/segoeui.ttf",
            "C:/Windows/Fonts/tahoma.ttf"
        };
        for (String path : candidates) {
            if (new File(path).exists()) {
                return BaseFont.createFont(path, BaseFont.IDENTITY_H, BaseFont.EMBEDDED);
            }
        }
        return BaseFont.createFont(BaseFont.HELVETICA, BaseFont.WINANSI, BaseFont.NOT_EMBEDDED);
    }
}
