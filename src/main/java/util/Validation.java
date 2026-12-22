package util;

import java.time.LocalDate;
import java.time.ZoneId;
import java.util.Locale;

/** Shared server-side checks; browser validation is only a convenience. */
public final class Validation {
    public static final ZoneId CLINIC_ZONE = ZoneId.of("Asia/Ho_Chi_Minh");
    private Validation() {}

    public static LocalDate today() { return LocalDate.now(CLINIC_ZONE); }

    public static String text(String value, String field, int max) {
        if (value == null || value.isBlank() || value.strip().length() > max)
            throw new IllegalArgumentException(field + " không được để trống và tối đa " + max + " ký tự.");
        return value.strip();
    }

    public static String optional(String value, String field, int max) {
        return value == null || value.isBlank() ? "" : text(value, field, max);
    }

    public static String email(String value) {
        String email = text(value, "Email", 100).toLowerCase(Locale.ROOT);
        if (!email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$"))
            throw new IllegalArgumentException("Email không đúng định dạng.");
        return email;
    }

    public static String phone(String value) {
        String phone = text(value, "Số điện thoại", 20);
        if (!phone.matches("\\+?[0-9 ()-]{9,20}"))
            throw new IllegalArgumentException("Số điện thoại không hợp lệ.");
        return phone;
    }

    public static int positive(String value) {
        int number = Integer.parseInt(value);
        if (number <= 0) throw new IllegalArgumentException("Mã hoặc số lượng phải lớn hơn 0.");
        return number;
    }

    public static long nonNegative(String value, long max) {
        long number = Long.parseLong(value);
        if (number < 0 || number > max) throw new IllegalArgumentException("Giá trị ngoài phạm vi cho phép.");
        return number;
    }

    public static LocalDate bookingDate(String value) {
        try {
            LocalDate date = LocalDate.parse(value);
            if (date.isBefore(today()) || date.isAfter(today().plusDays(90)))
                throw new IllegalArgumentException("Chỉ được đặt lịch từ hôm nay đến 90 ngày tới.");
            return date;
        } catch (java.time.format.DateTimeParseException | NullPointerException e) {
            throw new IllegalArgumentException("Ngày khám không hợp lệ.");
        }
    }
}
