package util;

public class DocumentoUtil {

    private DocumentoUtil() {
    }

    public static String soloNumeros(String valor) {
        if (valor == null) {
            return "";
        }
        return valor.replaceAll("\\D", "");
    }

    public static boolean esDniValido(String dni) {
        return soloNumeros(dni).matches("\\d{8}");
    }

    public static boolean esRucValido(String ruc) {
        String numero = soloNumeros(ruc);

        if (!numero.matches("\\d{11}")) {
            return false;
        }

        int[] factores = {5, 4, 3, 2, 7, 6, 5, 4, 3, 2};
        int suma = 0;

        for (int i = 0; i < factores.length; i++) {
            suma += Character.getNumericValue(numero.charAt(i)) * factores[i];
        }

        int resto = suma % 11;
        int digito = 11 - resto;

        if (digito == 10) {
            digito = 0;
        } else if (digito == 11) {
            digito = 1;
        }

        return digito == Character.getNumericValue(numero.charAt(10));
    }

    public static boolean esDocumentoValido(String tipoDocumento, String numeroDocumento) {
        if ("DNI".equalsIgnoreCase(tipoDocumento)) {
            return esDniValido(numeroDocumento);
        }

        if ("RUC".equalsIgnoreCase(tipoDocumento)) {
            return esRucValido(numeroDocumento);
        }

        return false;
    }
}
