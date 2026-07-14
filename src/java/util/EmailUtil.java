package util;

import jakarta.mail.Message;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

import java.util.Properties;

public class EmailUtil {

    private static final String CORREO_EMISOR = obtenerConfig("SMTP_USER", "hliniquert18@gmail.com");
    private static final String PASSWORD_APP = obtenerConfig("SMTP_PASS", "utp123456");

    public static boolean enviarCorreo(String destino, String asunto, String contenidoHtml) {

        try {
            Properties props = new Properties();

            props.put("mail.smtp.host", "smtp.gmail.com");
            props.put("mail.smtp.port", "587");
            props.put("mail.smtp.auth", "true");
            props.put("mail.smtp.starttls.enable", "true");
            props.put("mail.smtp.ssl.trust", "smtp.gmail.com");
            props.put("mail.smtp.connectiontimeout", "15000");
            props.put("mail.smtp.timeout", "15000");
            props.put("mail.smtp.writetimeout", "15000");

            Session session = Session.getInstance(props,
                    new jakarta.mail.Authenticator() {
                        @Override
                        protected PasswordAuthentication getPasswordAuthentication() {
                            return new PasswordAuthentication(CORREO_EMISOR, PASSWORD_APP);
                        }
                    });
            session.setDebug(false);
            Message mensaje = new MimeMessage(session);

            mensaje.setFrom(new InternetAddress(CORREO_EMISOR, "FactuStart"));
            mensaje.setRecipients(
                    Message.RecipientType.TO,
                    InternetAddress.parse(destino)
            );

            mensaje.setSubject(asunto);
            mensaje.setContent(contenidoHtml, "text/html; charset=utf-8");

            Transport.send(mensaje);

            System.out.println("Correo enviado correctamente a: " + destino);
            return true;

        } catch (Exception e) {
            System.out.println("Error enviando correo: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    private static String obtenerConfig(String nombre, String valorDefecto) {
        String valor = System.getenv(nombre);

        if (valor == null || valor.trim().isEmpty()) {
            valor = System.getProperty(nombre);
        }

        return valor == null || valor.trim().isEmpty() ? valorDefecto : valor.trim();
    }
}
