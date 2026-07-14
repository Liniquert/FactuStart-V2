package controlador;

import dao.UsuarioDAO;
import modelo.Usuario;
import util.EmailUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.util.UUID;

@WebServlet(name = "RegistroServlet", urlPatterns = {"/RegistroServlet"})
public class RegistroServlet extends HttpServlet {

    UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String nombreCompleto = request.getParameter("nombreCompleto");
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if (usuarioDAO.existeEmail(email)) {
            Usuario existente = usuarioDAO.buscarPorEmail(email);

            if (existente != null && "PENDIENTE".equals(existente.getEstado())) {
                response.sendRedirect(request.getContextPath() + "/reenviarActivacion.jsp?email=" + email);
                return;
            }

            response.sendRedirect(request.getContextPath() + "/registro.jsp?error=email");
            return;
        }

        Usuario usuario = new Usuario();

        usuario.setNombreCompleto(nombreCompleto);
        usuario.setEmail(email);
        usuario.setPasswordHash(password);
        usuario.setRol("EMPRENDEDOR");
        usuario.setEstado("PENDIENTE");

        int idUsuario = usuarioDAO.registrarYObtenerId(usuario);

        if (idUsuario > 0) {
            String token = UUID.randomUUID().toString();
            usuarioDAO.guardarTokenActivacion(idUsuario, token);

            String enlace = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort()
                    + request.getContextPath() + "/ActivarCuentaServlet?token=" + token;

            String contenido = "<h2>Bienvenido a FactuStart</h2>"
                    + "<p>Hola " + nombreCompleto + ", tu cuenta fue creada correctamente.</p>"
                    + "<p>Para activarla, abre el siguiente enlace:</p>"
                    + "<p><a href='" + enlace + "'>Activar mi cuenta</a></p>"
                    + "<p>Si no creaste esta cuenta, puedes ignorar este mensaje.</p>";

            boolean correoEnviado = EmailUtil.enviarCorreo(email, "Activa tu cuenta de FactuStart", contenido);

            if (correoEnviado) {
                response.sendRedirect(request.getContextPath() + "/login.jsp?registro=pendiente");
            } else {
                response.sendRedirect(request.getContextPath() + "/registro.jsp?error=correo");
            }

        } else {
            response.sendRedirect(request.getContextPath() + "/registro.jsp?error=1");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/registro.jsp");
    }
}
