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

@WebServlet(name = "ReenviarActivacionServlet", urlPatterns = {"/ReenviarActivacionServlet"})
public class ReenviarActivacionServlet extends HttpServlet {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        Usuario usuario = usuarioDAO.buscarPorEmail(email);

        if (usuario == null) {
            response.sendRedirect(request.getContextPath() + "/reenviarActivacion.jsp?error=noexiste");
            return;
        }

        if ("ACTIVO".equals(usuario.getEstado())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?activacion=ok");
            return;
        }

        if (!"PENDIENTE".equals(usuario.getEstado())) {
            response.sendRedirect(request.getContextPath() + "/reenviarActivacion.jsp?error=estado");
            return;
        }

        String token = UUID.randomUUID().toString();
        usuarioDAO.guardarTokenActivacion(usuario.getIdUsuario(), token);

        String enlace = request.getScheme() + "://" + request.getServerName() + ":" + request.getServerPort()
                + request.getContextPath() + "/ActivarCuentaServlet?token=" + token;

        String contenido = "<h2>Activa tu cuenta de FactuStart</h2>"
                + "<p>Hola " + usuario.getNombreCompleto() + ".</p>"
                + "<p>Abre este enlace para activar tu cuenta:</p>"
                + "<p><a href='" + enlace + "'>Activar mi cuenta</a></p>"
                + "<p>Si no solicitaste este correo, puedes ignorarlo.</p>";

        boolean enviado = EmailUtil.enviarCorreo(usuario.getEmail(), "Activa tu cuenta de FactuStart", contenido);

        if (enviado) {
            response.sendRedirect(request.getContextPath() + "/reenviarActivacion.jsp?enviado=1");
        } else {
            response.sendRedirect(request.getContextPath() + "/reenviarActivacion.jsp?error=correo");
        }
    }
}
