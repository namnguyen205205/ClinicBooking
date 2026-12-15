package util;

import jakarta.mail.*;
import jakarta.mail.internet.*;

import java.util.Properties;

public class EmailUtil {
    // Thay bang Gmail & App Password cua nhom khi demo gui mail that
    private static final String FROM_EMAIL = "your_clinic_email@gmail.com";
    private static final String APP_PASSWORD = "xxxx xxxx xxxx xxxx";

    public static void sendHtmlEmailAsync(String toEmail, String subject, String htmlBody) {
        if (toEmail == null || toEmail.isBlank()) return;
        if ("your_clinic_email@gmail.com".equals(FROM_EMAIL)) {
            System.out.println("[EmailUtil - Demo Mode] Bo qua gui SMTP vi chua cau hinh App Password. To: "
                    + toEmail + " | Subject: " + subject);
            return;
        }
        new Thread(() -> sendHtmlEmail(toEmail, subject, htmlBody)).start();
    }

    public static void sendHtmlEmail(String toEmail, String subject, String htmlBody) {
        if (toEmail == null || toEmail.isBlank() || "your_clinic_email@gmail.com".equals(FROM_EMAIL)) {
            return;
        }
        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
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
        } catch (Exception e) {
            System.err.println("[EmailUtil] Gui email that bai: " + e.getMessage());
        }
    }
}
