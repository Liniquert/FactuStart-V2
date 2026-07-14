package controlador;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import modelo.Usuario;
import util.DocumentoUtil;
import util.SunatRucService;

import java.io.IOException;

@WebServlet(name = "SunatConsultaServlet", urlPatterns = {"/SunatConsultaServlet"})
public class SunatConsultaServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sesion = request.getSession(false);
        Usuario usuario = sesion != null ? (Usuario) sesion.getAttribute("usuario") : null;

        if (usuario == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String ruc = DocumentoUtil.soloNumeros(request.getParameter("ruc"));
        String rutaPadron = getServletContext().getRealPath("/WEB-INF/data/padron_reducido_ruc.txt");

        SunatRucService.Resultado resultado = new SunatRucService().consultar(ruc, rutaPadron);

        request.setAttribute("rucConsultado", ruc);
        request.setAttribute("resultadoSunat", resultado);
        request.getRequestDispatcher("sunat.jsp").forward(request, response);
    }
}
