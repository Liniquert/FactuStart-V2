package util;

import java.nio.file.Files;
import java.nio.file.Path;

public class UploadPathUtil {

    public static Path carpetaLogos() {
        String configurada = System.getenv("FACTUSTART_UPLOAD_DIR");
        if (configurada == null || configurada.trim().isEmpty()) {
            configurada = System.getProperty("FACTUSTART_UPLOAD_DIR");
        }

        Path base = (configurada == null || configurada.trim().isEmpty())
                ? Path.of(System.getProperty("user.home"), "factustart-uploads")
                : Path.of(configurada.trim());

        return base.resolve("logos");
    }

    public static Path logoPath(int idNegocio) {
        return carpetaLogos().resolve("logo-" + idNegocio + ".png");
    }

    public static boolean logoExiste(int idNegocio) {
        return Files.exists(logoPath(idNegocio));
    }
}
