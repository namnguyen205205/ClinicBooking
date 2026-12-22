package dal;

import model.PrescriptionItem;
import org.junit.jupiter.api.*;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import java.nio.file.*;
import java.sql.*;
import java.util.*;
import java.util.concurrent.*;
import static org.junit.jupiter.api.Assertions.*;

/** Opt-in: creates and drops ONLY its own randomly named test database. */
@EnabledIfEnvironmentVariable(named="CLINIC_TEST_SERVER_URL", matches=".+")
class ClinicIntegrationTest {
    static String database;
    static String server;
    static Connection admin() throws SQLException {
        return DriverManager.getConnection(server, "root", System.getenv("CLINIC_DB_PASSWORD"));
    }
    @BeforeAll static void seed() throws Exception {
        server = System.getenv("CLINIC_TEST_SERVER_URL");
        database = "clinic_booking_test_" + UUID.randomUUID().toString().replace("-", "");
        try (Connection c = admin(); Statement s = c.createStatement()) {
            s.execute("CREATE DATABASE `" + database + "` CHARACTER SET utf8mb4");
        }
        System.setProperty("CLINIC_DB_URL", server + database + "?serverTimezone=Asia/Ho_Chi_Minh&characterEncoding=UTF-8");
        String script = Files.readString(Path.of("database/clinic_db.sql"));
        script = script.replaceAll("(?m)^--.*$", "");
        try (Connection c = DBContext.getConnection(); Statement s = c.createStatement()) {
            for (String sql : script.split(";")) {
                sql = sql.strip();
                if (sql.isEmpty() || sql.startsWith("CREATE DATABASE") || sql.startsWith("USE ")) continue;
                s.execute(sql);
            }
        }
    }
    @AfterAll static void cleanup() throws Exception {
        if (database != null && database.matches("clinic_booking_test_[0-9a-f]{32}")) {
            try (Connection c = admin(); Statement s = c.createStatement()) { s.execute("DROP DATABASE `" + database + "`"); }
        }
        System.clearProperty("CLINIC_DB_URL");
    }
    static long query(String sql) throws Exception {
        try (Connection c=DBContext.getConnection(); Statement s=c.createStatement(); ResultSet rs=s.executeQuery(sql)) {
            rs.next(); return rs.getLong(1);
        }
    }
    static void update(String sql) throws Exception {
        try (Connection c=DBContext.getConnection(); Statement s=c.createStatement()) { s.executeUpdate(sql); }
    }
    static java.sql.Date future(int days) { return java.sql.Date.valueOf(util.Validation.today().plusDays(days)); }
    static int fixture(String status, int days) throws Exception {
        String code="TEST"+UUID.randomUUID().toString().replace("-", "").substring(0,16);
        try (Connection c=DBContext.getConnection(); PreparedStatement p=c.prepareStatement(
                "INSERT INTO appointments(booking_code,patient_id,patient_profile_id,doctor_id,appointment_date,slot_id,status) VALUES (?,6,1,1,?,12,?)", Statement.RETURN_GENERATED_KEYS)) {
            p.setString(1,code); p.setDate(2,future(days)); p.setString(3,status); p.executeUpdate();
            try(ResultSet rs=p.getGeneratedKeys()){rs.next();return rs.getInt(1);}
        }
    }
    @Test void concurrentBookingsAllowOnlyOne() throws Exception {
        ExecutorService pool=Executors.newFixedThreadPool(2);
        try {
            CountDownLatch ready=new CountDownLatch(2), go=new CountDownLatch(1);
            Callable<String> book=()->{ ready.countDown(); go.await(); return new AppointmentDAO().createBooking(6,1,1,null,future(3),1,"Kiểm thử"); };
            Future<String> a=pool.submit(book), b=pool.submit(book);
            assertTrue(ready.await(5,TimeUnit.SECONDS)); go.countDown();
            long successes=java.util.stream.Stream.of(a.get(15,TimeUnit.SECONDS),b.get(15,TimeUnit.SECONDS)).filter(Objects::nonNull).count();
            assertEquals(1,successes);
        } finally {pool.shutdownNow();}
    }
    @Test void rejectsWrongSpecialtyAndProfile() {
        AppointmentDAO dao=new AppointmentDAO();
        assertNull(dao.createBooking(6,1,1,3,future(4),1,"Kiểm thử"));
        assertNull(dao.createBooking(5,1,1,null,future(4),1,"Kiểm thử"));
    }
    @Test void respectsClosedSchedule() throws Exception {
        update("INSERT INTO doctor_schedules(doctor_id,work_date,status) VALUES(1,'"+future(5)+"',0)");
        assertNull(new AppointmentDAO().createBooking(6,1,1,null,future(5),1,"Kiểm thử"));
    }
    @Test void cannotCheckInFutureAppointment() throws Exception {
        int id=fixture("CONFIRMED",6);
        AppointmentDAO dao=new AppointmentDAO();
        assertNull(dao.checkInByCode(dao.getById(id).getBookingCode()));
    }
    @Test void queueAllocationIsSerialized() throws Exception {
        AppointmentDAO dao=new AppointmentDAO();
        int first=fixture("CONFIRMED",0), second=fixture("CONFIRMED",0);
        ExecutorService pool=Executors.newFixedThreadPool(2);
        try {
            var a=pool.submit(()->dao.checkInByCode(dao.getById(first).getBookingCode()));
            var b=pool.submit(()->dao.checkInByCode(dao.getById(second).getBookingCode()));
            assertNotEquals(a.get(15,TimeUnit.SECONDS).getQueueNumber(),b.get(15,TimeUnit.SECONDS).getQueueNumber());
        } finally {pool.shutdownNow();}
    }
    @Test void examCreatesInvoiceExactlyOnce() throws Exception {
        int id=fixture("CHECKED_IN",0);
        MedicalRecordDAO dao=new MedicalRecordDAO();
        assertTrue(dao.completeExamAndCreateInvoice(id,"Kiểm thử", "",null,List.of()));
        assertFalse(dao.completeExamAndCreateInvoice(id,"Kiểm thử", "",null,List.of()));
        int invoice=(int)query("SELECT id FROM invoices WHERE appointment_id="+id);
        assertTrue(new InvoiceDAO().markPaid(invoice,"CASH"));
        assertFalse(new InvoiceDAO().markPaid(invoice,"VIETQR"));
        assertFalse(new AppointmentDAO().updateStatusByAdmin(id,"CANCELLED"));
    }
    @Test void insufficientStockRollsBackEverything() throws Exception {
        int id=fixture("CHECKED_IN",0);
        long stock=query("SELECT stock_quantity FROM medicines WHERE id=1");
        PrescriptionItem item=new PrescriptionItem(); item.setMedicineId(1);item.setQuantity(9999);item.setDosage("Kiểm thử");
        assertFalse(new MedicalRecordDAO().completeExamAndCreateInvoice(id,"Kiểm thử","",null,List.of(item)));
        assertEquals(stock,query("SELECT stock_quantity FROM medicines WHERE id=1"));
        assertEquals(0,query("SELECT COUNT(*) FROM medical_records WHERE appointment_id="+id));
    }
    @Test void invalidPrescriptionAndUnCheckedAppointmentAreRejected() throws Exception {
        int id=fixture("CONFIRMED",0);
        MedicalRecordDAO dao=new MedicalRecordDAO();
        assertFalse(dao.completeExamAndCreateInvoice(id,"Kiểm thử","",null,List.of()));
        PrescriptionItem item=new PrescriptionItem();item.setMedicineId(1);item.setQuantity(-1);
        assertFalse(dao.completeExamAndCreateInvoice(id,"Kiểm thử","",null,List.of(item)));
    }
    @Test void registrationAndLegacyUpgradeWork() throws Exception {
        UserDAO dao=new UserDAO();
        assertNotNull(dao.login("patient@clinic.vn","123456"));
        assertEquals(1,query("SELECT COUNT(*) FROM users WHERE email='patient@clinic.vn' AND password_hash LIKE '$2a$12$%'"));
        assertTrue(dao.registerPatient("Test", "new@example.com", "Password123!", "0901234567"));
        assertNotNull(dao.login("NEW@example.com","Password123!"));
        assertNull(dao.login("new@example.com","wrong"));
    }
}
