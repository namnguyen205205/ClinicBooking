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
        Document doc = new Document(PageSize.A4, 40, 40, 40, 40);
        PdfWriter.getInstance(doc, out);
        doc.open();

        BaseFont bf = loadUnicodeFont();
        Font titleFont = new Font(bf, 18, Font.BOLD, new Color(13, 110, 253));
        Font subTitleFont = new Font(bf, 12, Font.BOLD, Color.DARK_GRAY);
        Font boldFont = new Font(bf, 11, Font.BOLD);
        Font normalFont = new Font(bf, 11, Font.NORMAL);
        Font smallFont = new Font(bf, 9, Font.ITALIC, Color.GRAY);

        Paragraph header = new Paragraph("PHONG KHAM DA KHOA CLINICCARE", titleFont);
        header.setAlignment(Element.ALIGN_CENTER);
        doc.add(header);

        Paragraph sub = new Paragraph("PHIEU KET QUA KHAM BENH & DON THUOC", subTitleFont);
        sub.setAlignment(Element.ALIGN_CENTER);
        sub.setSpacingAfter(16);
        doc.add(sub);

        PdfPTable infoTable = new PdfPTable(2);
        infoTable.setWidthPercentage(100);
        infoTable.setSpacingAfter(12);
        addInfoCell(infoTable, "Ma lich hen: " + appt.getBookingCode(), boldFont);
        addInfoCell(infoTable, "Ngay kham: " + appt.getAppointmentDate() + " (" + appt.getSlotLabel() + ")", normalFont);
        addInfoCell(infoTable, "Benh nhan: " + appt.getPatientName(), boldFont);
        addInfoCell(infoTable, "So dien thoai: " + (appt.getPatientPhone() != null ? appt.getPatientPhone() : "-"), normalFont);
        addInfoCell(infoTable, "Bac si kham: " + appt.getDoctorName(), normalFont);
        addInfoCell(infoTable, "Chuyen khoa / Phong: " + appt.getSpecialtyName() + " - " + appt.getRoomNumber(), normalFont);
        doc.add(infoTable);

        doc.add(new Paragraph("Chan doan: " + record.getDiagnosis(), boldFont));
        if (record.getDoctorNotes() != null && !record.getDoctorNotes().isBlank()) {
            Paragraph notes = new Paragraph("Loi dan bac si: " + record.getDoctorNotes(), normalFont);
            notes.setSpacingBefore(4);
            doc.add(notes);
        }
        if (record.getReExamDate() != null) {
            Paragraph reExam = new Paragraph("Ngay hen tai kham: " + record.getReExamDate(), boldFont);
            reExam.setSpacingBefore(4);
            doc.add(reExam);
        }

        Paragraph rxTitle = new Paragraph("CHI TIET DON THUOC", subTitleFont);
        rxTitle.setSpacingBefore(14);
        rxTitle.setSpacingAfter(8);
        doc.add(rxTitle);

        NumberFormat vnFormat = NumberFormat.getInstance(new Locale("vi", "VN"));
        PdfPTable table = new PdfPTable(new float[]{1f, 3.5f, 1.2f, 1.2f, 3.5f, 1.8f});
        table.setWidthPercentage(100);
        String[] headers = {"STT", "Ten thuoc", "DVT", "SL", "Lieu dung", "Thanh tien"};
        for (String h : headers) {
            PdfPCell cell = new PdfPCell(new Phrase(h, boldFont));
            cell.setBackgroundColor(new Color(230, 240, 255));
            cell.setPadding(6);
            table.addCell(cell);
        }

        long totalMed = 0;
        int idx = 1;
        for (PrescriptionItem item : record.getItems()) {
            table.addCell(makeCell(String.valueOf(idx++), normalFont));
            table.addCell(makeCell(item.getMedicineName(), normalFont));
            table.addCell(makeCell(item.getUnit(), normalFont));
            table.addCell(makeCell(String.valueOf(item.getQuantity()), normalFont));
            table.addCell(makeCell(item.getDosage(), normalFont));
            table.addCell(makeCell(vnFormat.format(item.getLineTotal()) + " d", normalFont));
            totalMed += item.getLineTotal();
        }
        doc.add(table);

        Paragraph totalP = new Paragraph("Tong tien thuoc: " + vnFormat.format(totalMed) + " VND", boldFont);
        totalP.setAlignment(Element.ALIGN_RIGHT);
        totalP.setSpacingBefore(10);
        doc.add(totalP);

        Paragraph sign = new Paragraph("\nBac si dieu tri\n(Ky va ghi ro ho ten)\n\n" + appt.getDoctorName(), normalFont);
        sign.setAlignment(Element.ALIGN_RIGHT);
        sign.setSpacingBefore(20);
        doc.add(sign);

        Paragraph footer = new Paragraph("Cam on quy khach da tin tuong ClinicCare!", smallFont);
        footer.setAlignment(Element.ALIGN_CENTER);
        footer.setSpacingBefore(24);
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
