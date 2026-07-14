package util;

import java.io.BufferedReader;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

public class SunatRucService {

    public static class Resultado {
        private final boolean formatoValido;
        private final boolean padronDisponible;
        private final boolean existe;
        private final String mensaje;
        private final String razonSocial;
        private final String direccion;

        public Resultado(boolean formatoValido, boolean padronDisponible, boolean existe, String mensaje, String razonSocial, String direccion) {
            this.formatoValido = formatoValido;
            this.padronDisponible = padronDisponible;
            this.existe = existe;
            this.mensaje = mensaje;
            this.razonSocial = razonSocial;
            this.direccion = direccion;
        }

        public boolean isFormatoValido() {
            return formatoValido;
        }

        public boolean isPadronDisponible() {
            return padronDisponible;
        }

        public boolean isExiste() {
            return existe;
        }

        public String getMensaje() {
            return mensaje;
        }

        public String getRazonSocial() {
            return razonSocial;
        }

        public String getDireccion() {
            return direccion;
        }
    }

    public Resultado consultar(String ruc, String rutaPadron) {
        String numero = DocumentoUtil.soloNumeros(ruc);

        if (!DocumentoUtil.esRucValido(numero)) {
            return new Resultado(false, false, false, "RUC invalido. Revisa los 11 digitos.", "", "");
        }

        if (rutaPadron == null) {
            return new Resultado(true, false, false, "RUC valido por digito verificador. Falta cargar el padron SUNAT para confirmar existencia.", "", "");
        }

        Path archivo = Path.of(rutaPadron);

        if (!Files.exists(archivo)) {
            return new Resultado(true, false, false, "RUC valido por digito verificador. Coloca el padron reducido SUNAT para verificar existencia.", "", "");
        }

        try (BufferedReader reader = Files.newBufferedReader(archivo, StandardCharsets.UTF_8)) {
            String linea;

            while ((linea = reader.readLine()) != null) {
                if (linea.startsWith(numero + "|")) {
                    String[] partes = linea.split("\\|");
                    String razonSocial = partes.length > 1 ? partes[1] : "";
                    String direccion = armarDireccion(partes);
                    return new Resultado(true, true, true, "RUC encontrado en el padron SUNAT local.", razonSocial, direccion);
                }
            }
        } catch (IOException e) {
            return new Resultado(true, true, false, "No se pudo leer el padron SUNAT: " + e.getMessage(), "", "");
        }

        return new Resultado(true, true, false, "RUC valido, pero no fue encontrado en el padron SUNAT local.", "", "");
    }

    private String armarDireccion(String[] partes) {
        if (partes.length <= 5) {
            return "";
        }

        StringBuilder direccion = new StringBuilder();

        for (int i = 5; i < partes.length; i++) {
            String valor = partes[i] == null ? "" : partes[i].trim();
            if (!valor.isEmpty() && !"-".equals(valor)) {
                if (direccion.length() > 0) {
                    direccion.append(" ");
                }
                direccion.append(valor);
            }
        }

        return direccion.toString();
    }
}
