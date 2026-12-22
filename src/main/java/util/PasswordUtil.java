package util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import org.mindrot.jbcrypt.BCrypt;

public class PasswordUtil {
    public static void validateNew(String raw) {
        if (raw == null || raw.length() < 8 || raw.getBytes(StandardCharsets.UTF_8).length > 72 || raw.indexOf('\0') >= 0)
            throw new IllegalArgumentException("Mật khẩu cần ít nhất 8 ký tự và tối đa 72 byte UTF-8.");
    }

    public static String hash(String raw) {
        validateNew(raw);
        return BCrypt.hashpw(raw, BCrypt.gensalt(12));
    }

    public static boolean isLegacy(String stored) {
        return stored != null && stored.matches("[0-9a-f]{64}");
    }

    public static boolean verify(String raw, String stored) {
        if (raw == null || stored == null || raw.length() > 1024) return false;
        if (isLegacy(stored)) {
            return MessageDigest.isEqual(sha256(raw).getBytes(StandardCharsets.US_ASCII),
                    stored.getBytes(StandardCharsets.US_ASCII));
        }
        if (raw.getBytes(StandardCharsets.UTF_8).length > 72 || raw.indexOf('\0') >= 0) return false;
        try { return BCrypt.checkpw(raw, stored); }
        catch (IllegalArgumentException e) { return false; }
    }

    /** Upgrade existing demo accounts (including six-character demo passwords). */
    public static String upgrade(String raw) {
        if (raw == null || raw.getBytes(StandardCharsets.UTF_8).length > 72 || raw.indexOf('\0') >= 0)
            throw new IllegalArgumentException("Cần đặt lại mật khẩu cho tài khoản này.");
        return BCrypt.hashpw(raw, BCrypt.gensalt(12));
    }

    // Compatibility only: new passwords must use hash().
    public static String sha256(String raw) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(raw.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder();
            for (byte b : hash) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (Exception e) {
            throw new RuntimeException("Loi ma hoa mat khau", e);
        }
    }
}
