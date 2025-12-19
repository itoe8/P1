package logica;

import java.io.File;
import java.util.Properties;
import javax.mail.Session;
import javax.mail.Authenticator;
import javax.mail.PasswordAuthentication;
import javax.mail.Message;
import javax.mail.Transport;
import javax.mail.internet.MimeMessage;
import javax.mail.internet.InternetAddress;
import javax.mail.internet.MimeBodyPart;
import javax.mail.internet.MimeMultipart;
import javax.activation.DataHandler;
import javax.activation.FileDataSource;
import javax.mail.Multipart;


public class MyMail {

    private static final String USERNAME = "ddiaz4@milaifontanals.org";
    private static final String PASSWORD = "vinl abyi akdb ewds"; // ⚠️ Contrasenya d'aplicació de Gmail
    private static final String HOST = "smtp.gmail.com";
    private static final int PORT = 465; // també pots usar 587 amb TLS si vols

    /**
     * Envia un correu amb suport per HTML, múltiples destinataris i adjunt opcional.
     * @param destinatarios cadena amb correus separats per comes
     * @param subject assumpte del missatge
     * @param body cos del missatge (HTML permès)
     * @param adjunt fitxer a adjuntar (pot ser null)
     * @return true si s’envia correctament, false si hi ha error
     */
    public static boolean enviarCorreu(String destinatarios, String subject, String body, File adjunt) {
        try {
            // --- Propietats SMTP ---
            Properties props = new Properties();
props.put("mail.smtp.host", "smtp.gmail.com");
props.put("mail.smtp.port", "587");
props.put("mail.smtp.auth", "true");
props.put("mail.smtp.starttls.enable", "true");  // <-- activa TLS
props.put("mail.smtp.ssl.trust", "smtp.gmail.com");
props.put("mail.mime.charset", "UTF-8");
            // --- Sessió autenticada ---
            Session session = Session.getInstance(props, new Authenticator() {
                @Override
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(USERNAME, PASSWORD);
                }
            });

            // --- Crear el missatge ---
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(USERNAME, "Practiques Java"));
            
            // Afegir múltiples destinataris separats per comes
            String[] correus = destinatarios.split(",");
            for (String correu : correus) {
                correu = correu.trim();
                if (!correu.isEmpty()) {
                    message.addRecipient(Message.RecipientType.TO, new InternetAddress(correu));
                }
            }

            message.setSubject(subject);

            // --- Cos del correu amb HTML i text alternatiu ---
            MimeBodyPart textPart = new MimeBodyPart();
            textPart.setContent(body, "text/html; charset=UTF-8");

            Multipart multipart = new MimeMultipart();
            multipart.addBodyPart(textPart);

            // --- Adjunt opcional ---
            if (adjunt != null && adjunt.exists()) {
                MimeBodyPart attachmentPart = new MimeBodyPart();
                attachmentPart.attachFile(adjunt);
                multipart.addBodyPart(attachmentPart);
            }

            message.setContent(multipart);

            // --- Enviament ---
            Transport.send(message);

            System.out.println("✅ Correu enviat correctament!");
            return true;

        } catch (Exception e) {
            System.err.println("❌ Error enviant correu: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }
}