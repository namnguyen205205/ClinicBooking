package util;

import jakarta.mail.*;
import jakarta.mail.internet.*;

import java.util.Properties;

public class EmailUtil {
    // Thay bang Gmail & App Password cua nhom khi demo gui mail that
    private static final String FROM_EMAIL = System.getenv("CLINIC_SMTP_USER");
    private static final String APP_PASSWORD = System.getenv("CLINIC_SMTP_PASSWORD");
    private static final java.util.concurrent.ThreadPoolExecutor MAIL_EXECUTOR =
        new java.util.concurrent.ThreadPoolExecutor(1, 2, 30, java.util.concurrent.TimeUnit.SECONDS,
            new java.util.concurrent.ArrayBlockingQueue<>(100), task -> {
                Thread thread = new Thread(task, "clinic-email"); thread.setDaemon(true); return thread;
            });

    public static boolean isConfigured() {
        return "true".equalsIgnoreCase(System.getenv("CLINIC_EMAIL_ENABLED"))
            && FROM_EMAIL != null && !FROM_EMAIL.isBlank() && APP_PASSWORD != null && !APP_PASSWORD.isBlank();
    }

    public static void shutdown() { MAIL_EXECUTOR.shutdownNow(); }

    public static String escapeHtml(String value) {
        return value == null ? "" : value.replace("&", "&amp;").replace("<", "&lt;")
                .replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }

    public static void sendHtmlEmailAsync(String toEmail, String subject, String htmlBody) {
        if (toEmail == null || toEmail.isBlank()) return;
        if (!isConfigured()) return;
        try { MAIL_EXECUTOR.execute(() -> sendHtmlEmail(toEmail, subject, htmlBody)); }
        catch (java.util.concurrent.RejectedExecutionException e) {
            System.err.println("[EmailUtil] Hàng đợi email đầy hoặc ứng dụng đang dừng.");
        }
    }

    public static boolean sendHtmlEmail(String toEmail, String subject, String htmlBody) {
        if (toEmail == null || toEmail.isBlank() || !isConfigured()) {
            return false;
        }
        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.starttls.required", "true");
        props.put("mail.smtp.ssl.checkserveridentity", "true");
        props.put("mail.smtp.connectiontimeout", "5000");
        props.put("mail.smtp.timeout", "10000");
        props.put("mail.smtp.writetimeout", "10000");
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");

        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(FROM_EMAIL, APP_PASSWORD);
            }
        });

        try {
            Message msg = new MimeMessage(session);
            msg.setFrom(new InternetAddress(FROM_EMAIL, "Phong kham ClinicCare", "UTF-8"));
            msg.setRecipients(Message.RecipientType.TO, InternetAddress.parse(toEmail));
            msg.setSubject(MimeUtility.encodeText(subject, "UTF-8", "B"));
            msg.setContent(htmlBody, "text/html; charset=UTF-8");
            Transport.send(msg);
            return true;
        } catch (Exception e) {
            System.err.println("[EmailUtil] Gui email that bai: " + e.getMessage());
        }
        return false;
    }
}
