package controlador;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import util.EmailUtil;

import java.io.IOException;

@WebServlet(name = "TestCorreoServlet", urlPatterns = {"/TestCorreoServlet"})
public class TestCorreoServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        String destino = "hliniquert18@gmail.com";

        String asunto = "Prueba de correo - FactuStart";

        String contenido = ""
                + "<h2>FactuStart</h2>"
                + "<p>Este es un correo de prueba.</p>"
                + "<p>Si recibes este mensaje, la configuración SMTP funciona correctamente.</p>";

        boolean enviado = EmailUtil.enviarCorreo(destino, asunto, contenido);

        response.setContentType("text/html;charset=UTF-8");

        if (enviado) {
            response.getWriter().println("<h2>Correo enviado correctamente.</h2>");
        } else {
            response.getWriter().println("<h2>Error al enviar correo. Revisa consola de NetBeans.</h2>");
        }
    }
}