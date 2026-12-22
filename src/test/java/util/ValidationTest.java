package util;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class ValidationTest {
    @Test void normalizesEmail() { assertEquals("user@example.com", Validation.email(" USER@Example.COM ")); }
    @Test void rejectsBadEmail() { assertThrows(IllegalArgumentException.class, () -> Validation.email("abc")); }
    @Test void rejectsBlankText() { assertThrows(IllegalArgumentException.class, () -> Validation.text("  ", "Tên", 100)); }
    @Test void rejectsOverlongText() { assertThrows(IllegalArgumentException.class, () -> Validation.text("abcd", "Tên", 3)); }
    @Test void rejectsNegativePrices() { assertThrows(IllegalArgumentException.class, () -> Validation.nonNegative("-1", 100)); }
    @Test void rejectsPastAndDistantDates() {
        assertThrows(IllegalArgumentException.class, () -> Validation.bookingDate(Validation.today().minusDays(1).toString()));
        assertThrows(IllegalArgumentException.class, () -> Validation.bookingDate(Validation.today().plusDays(91).toString()));
        assertEquals(Validation.today(), Validation.bookingDate(Validation.today().toString()));
    }
    @Test void rejectsMissingDates() { assertThrows(IllegalArgumentException.class, () -> Validation.bookingDate(null)); }
}
