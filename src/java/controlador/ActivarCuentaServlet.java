package controlador;

import dao.UsuarioDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

@WebServlet(name = "ActivarCuentaServlet", urlPatterns = {"/ActivarCuentaServlet"})
public class ActivarCuentaServlet extends HttpServlet {

    private final UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String token = request.getParameter("token");

        if (token == null || token.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?activacion=invalida");
            return;
        }

        boolean activada = usuarioDAO.activarCuenta(token);

        if (activada) {
            response.sendRedirect(request.getContextPath() + "/login.jsp?activacion=ok");
        } else {
            response.sendRedirect(request.getContextPath() + "/login.jsp?activacion=invalida");
        }
    }
}
