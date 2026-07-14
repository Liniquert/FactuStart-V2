package controlador;

import dao.UsuarioDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import modelo.Usuario;
import util.EmailUtil;

import java.io.IOException;
import java.util.UUID;

@WebServlet(name = "RecuperarPasswordServlet", urlPatterns = {"/RecuperarPasswordServlet"})
public class RecuperarPasswordServlet extends HttpServlet {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        Usuario usuario = usuarioDAO.buscarPorEmail(email);

        if (usuario != null && "ACTIVO".equals(usuario.getEstado())) {
            String token = UUID.randomUUID().toString();
            usuarioDAO.guardarTokenRecuperacion(usuario.getIdUsuario(), token);

            String enlace = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort()
                    + request.getContextPath() + "/nuevaPassword.jsp?token=" + token;

            String contenido = "<h2>Recuperacion de contrasena</h2>"
                    + "<p>Hola " + usuario.getNombreCompleto() + ".</p>"
                    + "<p>Para crear una nueva contrasena, abre este enlace:</p>"
                    + "<p><a href='" + enlace + "'>Crear nueva contrasena</a></p>"
                    + "<p>El enlace vence en 1 hora.</p>"
                    + "<p>Si no solicitaste este cambio, ignora este mensaje.</p>";

            EmailUtil.enviarCorreo(usuario.getEmail(), "Recupera tu contrasena de FactuStart", contenido);
        }

        response.sendRedirect(request.getContextPath() + "/recuperarPassword.jsp?enviado=1");
    }
}
