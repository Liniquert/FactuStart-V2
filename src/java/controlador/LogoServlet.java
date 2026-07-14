package controlador;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.OutputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import util.UploadPathUtil;

@WebServlet(name = "LogoServlet", urlPatterns = {"/LogoServlet"})
public class LogoServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int idNegocio = obtenerEntero(request.getParameter("idNegocio"));
        if (idNegocio <= 0) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        Path logo = UploadPathUtil.logoPath(idNegocio);
        if (!Files.exists(logo)) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        response.setContentType("image/png");
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");

        try (OutputStream out = response.getOutputStream()) {
            Files.copy(logo, out);
        }
    }

    private int obtenerEntero(String valor) {
        try {
            return Integer.parseInt(valor);
        } catch (Exception e) {
            return 0;
        }
    }
}
