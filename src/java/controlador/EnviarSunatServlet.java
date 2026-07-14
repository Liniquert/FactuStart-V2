package controlador;

import dao.ComprobanteDAO;
import dao.NegocioDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import modelo.Negocio;
import modelo.Usuario;

@WebServlet(name = "EnviarSunatServlet", urlPatterns = {"/EnviarSunatServlet"})
public class EnviarSunatServlet extends HttpServlet {

    private final ComprobanteDAO comprobanteDAO = new ComprobanteDAO();
    private final NegocioDAO negocioDAO = new NegocioDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sesion = request.getSession();
        Usuario usuario = (Usuario) sesion.getAttribute("usuario");

        if (usuario == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        Negocio negocio = negocioDAO.buscarPorUsuario(usuario.getIdUsuario());
        if (negocio == null) {
            response.sendRedirect(request.getContextPath() + "/configuracionInicial.jsp");
            return;
        }

        int idComprobante = obtenerEntero(request.getParameter("id"));
        String volver = request.getParameter("volver");
        String destino = "ver".equals(volver)
                ? "/verComprobante.jsp?id=" + idComprobante
                : "/historial.jsp";

        if (idComprobante <= 0) {
            String separador = destino.contains("?") ? "&" : "?";
            response.sendRedirect(request.getContextPath() + destino + separador + "sunat=error");
            return;
        }

        boolean enviado = comprobanteDAO.enviarSunat(idComprobante, negocio.getIdNegocio());
        String separador = destino.contains("?") ? "&" : "?";
        response.sendRedirect(request.getContextPath() + destino + separador + "sunat=" + (enviado ? "ok" : "error"));
    }

    private int obtenerEntero(String valor) {
        try {
            return Integer.parseInt(valor);
        } catch (Exception e) {
            return 0;
        }
    }
}
