package controller.admin;

import dal.InvoiceDAO;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import model.Invoice;
import org.apache.poi.ss.usermodel.*;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;

import java.io.IOException;
import java.util.List;

@WebServlet("/admin/export-excel")
public class ExportRevenueExcelServlet extends HttpServlet {
    private final InvoiceDAO invoiceDAO = new InvoiceDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        List<Invoice> invoices = invoiceDAO.getAll();

        resp.setContentType("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet");
        resp.setHeader("Content-Disposition", "attachment; filename=\"BaoCaoDoanhThu_ClinicCare.xlsx\"");

        try (Workbook wb = new XSSFWorkbook()) {
            Sheet sheet = wb.createSheet("Doanh Thu");

            CellStyle headerStyle = wb.createCellStyle();
            Font headerFont = wb.createFont();
            headerFont.setBold(true);
            headerStyle.setFont(headerFont);
            headerStyle.setFillForegroundColor(IndexedColors.LIGHT_CORNFLOWER_BLUE.getIndex());
            headerStyle.setFillPattern(FillPatternType.SOLID_FOREGROUND);

            String[] cols = {
                "Ma HD", "Ma lich hen", "Ngay kham", "Benh nhan", "Bac si", "Chuyen khoa",
                "Tien kham", "Tien dich vu", "Tien thuoc", "Tong cong", "Phuong thuc", "Trang thai"
            };
            Row headerRow = sheet.createRow(0);
            for (int i = 0; i < cols.length; i++) {
                Cell cell = headerRow.createCell(i);
                cell.setCellValue(cols[i]);
                cell.setCellStyle(headerStyle);
            }

            int rowIdx = 1;
            long grandTotalPaid = 0;
            for (Invoice inv : invoices) {
                Row row = sheet.createRow(rowIdx++);
                row.createCell(0).setCellValue(inv.getId());
                row.createCell(1).setCellValue(inv.getBookingCode());
                row.createCell(2).setCellValue(inv.getAppointmentDate() != null ? inv.getAppointmentDate().toString() : "");
                row.createCell(3).setCellValue(inv.getPatientName());
                row.createCell(4).setCellValue(inv.getDoctorName());
                row.createCell(5).setCellValue(inv.getSpecialtyName());
                row.createCell(6).setCellValue(inv.getConsultationFee());
                row.createCell(7).setCellValue(inv.getServiceFee());
                row.createCell(8).setCellValue(inv.getMedicineFee());
                row.createCell(9).setCellValue(inv.getTotalAmount());
                row.createCell(10).setCellValue(inv.getPaymentMethod());
                row.createCell(11).setCellValue(inv.getPaymentStatus());
                if ("PAID".equals(inv.getPaymentStatus())) {
                    grandTotalPaid += inv.getTotalAmount();
                }
            }

            Row totalRow = sheet.createRow(rowIdx + 1);
            Cell lbl = totalRow.createCell(8);
            lbl.setCellValue("TONG DA THU:");
            lbl.setCellStyle(headerStyle);
            Cell val = totalRow.createCell(9);
            val.setCellValue(grandTotalPaid);
            val.setCellStyle(headerStyle);

            for (int i = 0; i < cols.length; i++) {
                sheet.autoSizeColumn(i);
            }
            wb.write(resp.getOutputStream());
        }
    }
}
