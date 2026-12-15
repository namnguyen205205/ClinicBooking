package util;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

public class VietQRUtil {
    // Thay bang ma ngan hang (MB, VCB, TCB, ACB...) va so tai khoan demo cua nhom
    private static final String BANK_ID = "MB";
    private static final String ACCOUNT_NO = "0123456789";
    private static final String ACCOUNT_NAME = "PHONG KHAM CLINICCARE";

    public static String buildPaymentQrUrl(long amount, String bookingCode) {
        String info = URLEncoder.encode("THANHTOAN " + bookingCode, StandardCharsets.UTF_8);
        String name = URLEncoder.encode(ACCOUNT_NAME, StandardCharsets.UTF_8);
        return String.format(
            "https://img.vietqr.io/image/%s-%s-compact2.png?amount=%d&addInfo=%s&accountName=%s",
            BANK_ID, ACCOUNT_NO, amount, info, name
        );
    }

    public static String buildCheckInQrUrl(String bookingCode) {
        String data = URLEncoder.encode(bookingCode, StandardCharsets.UTF_8);
        return "https://api.qrserver.com/v1/create-qr-code/?size=200x200&data=" + data;
    }
}
