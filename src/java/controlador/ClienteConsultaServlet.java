package controlador;

import dao.ClienteDAO;
import dao.NegocioDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import modelo.Cliente;
import modelo.Negocio;
import modelo.Usuario;
import util.DocumentoUtil;
import util.SunatRucService;

import java.io.IOException;

@WebServlet(name = "ClienteConsultaServlet", urlPatterns = {"/ClienteConsultaServlet"})
public class ClienteConsultaServlet extends HttpServlet {

    private final ClienteDAO clienteDAO = new ClienteDAO();
    private final NegocioDAO negocioDAO = new NegocioDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");

        HttpSession sesion = request.getSession(false);
        Usuario usuario = sesion != null ? (Usuario) sesion.getAttribute("usuario") : null;

        if (usuario == null) {
            response.getWriter().write("{\"encontrado\":false,\"mensaje\":\"Sesion expirada\"}");
            return;
        }

        Negocio negocio = negocioDAO.buscarPorUsuario(usuario.getIdUsuario());

        if (negocio == null) {
            response.getWriter().write("{\"encontrado\":false,\"mensaje\":\"Configura primero el negocio\"}");
            return;
        }

        String tipo = request.getParameter("tipo");
        String documento = DocumentoUtil.soloNumeros(request.getParameter("documento"));

        if (!DocumentoUtil.esDocumentoValido(tipo, documento)) {
            response.getWriter().write("{\"encontrado\":false,\"mensaje\":\"Documento invalido\"}");
            return;
        }

        Cliente cliente = clienteDAO.buscarPorDocumentoPorNegocio(documento, negocio.getIdNegocio());

        if (cliente != null) {
            response.getWriter().write("{"
                    + "\"encontrado\":true,"
                    + "\"origen\":\"CLIENTES\","
                    + "\"nombre\":\"" + json(cliente.getRazonSocialNombre()) + "\","
                    + "\"direccion\":\"" + json(cliente.getDireccion()) + "\""
                    + "}");
            return;
        }

        if ("RUC".equalsIgnoreCase(tipo)) {
            String rutaPadron = getServletContext().getRealPath("/WEB-INF/data/padron_reducido_ruc.txt");
            SunatRucService.Resultado resultado = new SunatRucService().consultar(documento, rutaPadron);

            if (resultado.isExiste()) {
                response.getWriter().write("{"
                        + "\"encontrado\":true,"
                        + "\"origen\":\"SUNAT\","
                        + "\"nombre\":\"" + json(resultado.getRazonSocial()) + "\","
                        + "\"direccion\":\"" + json(resultado.getDireccion()) + "\""
                        + "}");
                return;
            }
        }

        response.getWriter().write("{\"encontrado\":false,\"mensaje\":\"No se encontraron datos para autollenar\"}");
    }

    private String json(String valor) {
        if (valor == null) {
            return "";
        }

        return valor
                .replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\r", " ")
                .replace("\n", " ");
    }
}
