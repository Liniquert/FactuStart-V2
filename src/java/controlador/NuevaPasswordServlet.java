package controlador;

import dao.UsuarioDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet(name = "NuevaPasswordServlet", urlPatterns = {"/NuevaPasswordServlet"})
public class NuevaPasswordServlet extends HttpServlet {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String token = request.getParameter("token");
        String password = request.getParameter("password");
        String confirmar = request.getParameter("confirmar");

        if (token == null || token.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?recuperacion=invalida");
            return;
        }

        if (password == null || password.length() < 6 || !password.equals(confirmar)) {
            response.sendRedirect(request.getContextPath() + "/nuevaPassword.jsp?token=" + token + "&error=1");
            return;
        }

        boolean actualizado = usuarioDAO.actualizarPasswordConToken(token, password);

        if (actualizado) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?recuperacion=ok");
        } else {
            response.sendRedirect(request.getContextPath() + "/login.jsp?recuperacion=invalida");
        }
    }
}
