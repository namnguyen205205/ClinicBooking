package util;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class PasswordUtilTest {
    @Test void hashesAndVerifiesWithLibrary() {
        String hash = PasswordUtil.hash("MatKhau123!");
        assertTrue(hash.startsWith("$2a$12$"));
        assertTrue(PasswordUtil.verify("MatKhau123!", hash));
        assertFalse(PasswordUtil.verify("sai", hash));
    }
    @Test void legacyAccountsRemainUsable() {
        assertTrue(PasswordUtil.verify("123456", PasswordUtil.sha256("123456")));
        String upgraded = PasswordUtil.upgrade("123456");
        assertTrue(PasswordUtil.verify("123456", upgraded));
        assertFalse(PasswordUtil.isLegacy(upgraded));
    }
    @Test void rejectsWeakNewPassword() { assertThrows(IllegalArgumentException.class, () -> PasswordUtil.hash("123456")); }
    @Test void rejectsOverlongUtf8() { assertThrows(IllegalArgumentException.class, () -> PasswordUtil.hash("ế".repeat(30))); }
    @Test void handlesMissingAndInvalidValues() {
        assertFalse(PasswordUtil.verify(null, "invalid"));
        assertFalse(PasswordUtil.verify("password", "invalid"));
    }
}
