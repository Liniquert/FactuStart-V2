package controlador;

import dao.NegocioDAO;
import dao.UsuarioDAO;
import modelo.Negocio;
import modelo.Usuario;
import util.DocumentoUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import util.UploadPathUtil;

@WebServlet(name = "NegocioServlet", urlPatterns = {"/NegocioServlet"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,
        maxFileSize = 2 * 1024 * 1024,
        maxRequestSize = 4 * 1024 * 1024
)
public class NegocioServlet extends HttpServlet {

    NegocioDAO negocioDAO = new NegocioDAO();
    UsuarioDAO usuarioDAO = new UsuarioDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sesion = request.getSession();
        Usuario usuario = (Usuario) sesion.getAttribute("usuario");

        if (usuario == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String accion = request.getParameter("accion");
        String ruc = DocumentoUtil.soloNumeros(request.getParameter("ruc"));
        String razonSocial = limpiar(request.getParameter("razonSocial"));
        String direccionFiscal = limpiar(request.getParameter("direccionFiscal"));
        String correoContacto = limpiar(request.getParameter("correoContacto"));
        String telefono = DocumentoUtil.soloNumeros(request.getParameter("telefono"));
        String paginaError = "actualizar".equals(accion) ? "/configuracion.jsp" : "/configuracionInicial.jsp";

        if ("actualizar".equals(accion)) {
            String passwordActual = request.getParameter("passwordActual");

            if (!usuarioDAO.validarPassword(usuario.getIdUsuario(), passwordActual)) {
                response.sendRedirect(request.getContextPath() + paginaError + "?error=password");
                return;
            }
        }

        if (razonSocial.isEmpty() || direccionFiscal.isEmpty() || correoContacto.isEmpty()) {
            response.sendRedirect(request.getContextPath() + paginaError + "?error=datos");
            return;
        }

        if (!DocumentoUtil.esRucValido(ruc)) {
            response.sendRedirect(request.getContextPath() + paginaError + "?error=ruc");
            return;
        }

        if (!telefono.matches("\\d{6,15}")) {
            response.sendRedirect(request.getContextPath() + paginaError + "?error=telefono");
            return;
        }

        if (!logoValido(request)) {
            response.sendRedirect(request.getContextPath() + paginaError + "?error=logo");
            return;
        }

        Negocio negocio = new Negocio();

        negocio.setIdUsuario(usuario.getIdUsuario());
        negocio.setRazonSocial(razonSocial);
        negocio.setRuc(ruc);
        negocio.setDireccionFiscal(direccionFiscal);
        negocio.setCorreoContacto(correoContacto);
        negocio.setTelefono(telefono);
        negocio.setEstado("ACTIVO");

        boolean registrado;

        if ("actualizar".equals(accion)) {
            Negocio actual = negocioDAO.buscarPorUsuario(usuario.getIdUsuario());

            if (actual == null) {
                response.sendRedirect(request.getContextPath() + "/configuracionInicial.jsp");
                return;
            }

            negocio.setIdNegocio(actual.getIdNegocio());
            registrado = negocioDAO.actualizar(negocio);

            if (registrado) {
                if (!guardarLogo(request, negocio.getIdNegocio())) {
                    response.sendRedirect(request.getContextPath() + "/configuracion.jsp?error=logo");
                    return;
                }
                sesion.setAttribute("negocio", negocioDAO.buscarPorUsuario(usuario.getIdUsuario()));
                response.sendRedirect(request.getContextPath() + "/configuracion.jsp?exito=1");
            } else {
                response.sendRedirect(request.getContextPath() + "/configuracion.jsp?error=1");
            }

            return;
        }

        registrado = negocioDAO.registrar(negocio);

        if (registrado) {
            Negocio registradoBD = negocioDAO.buscarPorUsuario(usuario.getIdUsuario());
            if (registradoBD != null) {
                if (!guardarLogo(request, registradoBD.getIdNegocio())) {
                    response.sendRedirect(request.getContextPath() + "/configuracionInicial.jsp?error=logo");
                    return;
                }
                sesion.setAttribute("negocio", registradoBD);
            }
            response.sendRedirect(request.getContextPath() + "/dashboard.jsp");
        } else {
            response.sendRedirect(request.getContextPath() + "/configuracionInicial.jsp?error=1");
        }
    }

    private boolean guardarLogo(HttpServletRequest request, int idNegocio) throws IOException, ServletException {
        Part logo = request.getPart("logoEmpresa");

        if (logo == null || logo.getSize() == 0) {
            return true;
        }

        String contentType = logo.getContentType();
        if (contentType == null || !contentType.startsWith("image/")) {
            return false;
        }

        try {
            Path carpeta = UploadPathUtil.carpetaLogos();
            Files.createDirectories(carpeta);

            Path destino = UploadPathUtil.logoPath(idNegocio);
            Files.copy(logo.getInputStream(), destino, StandardCopyOption.REPLACE_EXISTING);
            return true;
        } catch (Exception e) {
            System.out.println("Error guardar logo: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    private boolean logoValido(HttpServletRequest request) throws IOException, ServletException {
        Part logo = request.getPart("logoEmpresa");

        if (logo == null || logo.getSize() == 0) {
            return true;
        }

        String contentType = logo.getContentType();
        return contentType != null && contentType.startsWith("image/");
    }

    private String limpiar(String valor) {
        return valor == null ? "" : valor.trim();
    }
}
