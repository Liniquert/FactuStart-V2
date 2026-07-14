package controlador;

import dao.ClienteDAO;
import dao.NegocioDAO;
import modelo.Cliente;
import modelo.Negocio;
import modelo.Usuario;
import util.DocumentoUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet(name = "ClienteServlet", urlPatterns = {"/ClienteServlet"})
public class ClienteServlet extends HttpServlet {

    ClienteDAO clienteDAO = new ClienteDAO();
    NegocioDAO negocioDAO = new NegocioDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        String accion = request.getParameter("accion");

        if (accion == null) {
            accion = "listar";
        }

        switch (accion) {

            case "listar":
                request.setAttribute("clientes", clienteDAO.listar());
                request.getRequestDispatcher("clientes.jsp").forward(request, response);
                break;

            case "editar":
                int idEditar = Integer.parseInt(request.getParameter("id"));
                Cliente cliente = clienteDAO.buscarPorId(idEditar);
                request.setAttribute("cliente", cliente);
                request.setAttribute("clientes", clienteDAO.listar());
                request.getRequestDispatcher("clientes.jsp").forward(request, response);
                break;

            case "eliminar":
                int idEliminar = Integer.parseInt(request.getParameter("id"));
                clienteDAO.eliminar(idEliminar);
                response.sendRedirect("ClienteServlet?accion=listar");
                break;

            default:
                response.sendRedirect("ClienteServlet?accion=listar");
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String idCliente = request.getParameter("idCliente");
        HttpSession sesion = request.getSession(false);
        Usuario usuario = sesion != null ? (Usuario) sesion.getAttribute("usuario") : null;

        if (usuario == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        Negocio negocio = negocioDAO.buscarPorUsuario(usuario.getIdUsuario());

        if (negocio == null) {
            response.sendRedirect("configuracionInicial.jsp");
            return;
        }

        Cliente cliente = new Cliente();
        String tipoDocumento = request.getParameter("tipoDocumento");
        String numeroDocumento = DocumentoUtil.soloNumeros(request.getParameter("numeroDocumento"));

        if (!DocumentoUtil.esDocumentoValido(tipoDocumento, numeroDocumento)) {
            response.sendRedirect("ClienteServlet?accion=listar&error=documento");
            return;
        }

        cliente.setIdNegocio(negocio.getIdNegocio());
        cliente.setTipoDocumento(tipoDocumento);
        cliente.setNumeroDocumento(numeroDocumento);
        cliente.setRazonSocialNombre(request.getParameter("razonSocialNombre"));
        cliente.setDireccion(request.getParameter("direccion"));
        cliente.setEmail(request.getParameter("email"));
        cliente.setTelefono(request.getParameter("telefono"));

        if (idCliente == null || idCliente.isEmpty()) {

            clienteDAO.registrar(cliente);

        } else {

            cliente.setIdCliente(Integer.parseInt(idCliente));
            clienteDAO.actualizar(cliente);
        }

        response.sendRedirect("ClienteServlet?accion=listar");
    }
}
