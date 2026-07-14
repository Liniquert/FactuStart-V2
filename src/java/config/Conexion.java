package config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class Conexion {

    private Connection cn;

    private static final String URL =
            "jdbc:mysql://localhost:3306/factustart"
            + "?useSSL=false"
            + "&allowPublicKeyRetrieval=true"
            + "&serverTimezone=UTC";

    private static final String USUARIO = "root";
    private static final String PASSWORD = "3882281Li";

    public Connection conectar() {

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");

            cn = DriverManager.getConnection(
                    URL,
                    USUARIO,
                    PASSWORD
            );

            System.out.println("Conexión local exitosa");

        } catch (ClassNotFoundException e) {
            System.out.println(
                    "No se encontró el controlador de MySQL: "
                    + e.getMessage()
            );
            e.printStackTrace();

        } catch (SQLException e) {
            System.out.println(
                    "Error al conectar con MySQL: "
                    + e.getMessage()
            );
            e.printStackTrace();
        }

        return cn;
    }

    public void desconectar() {

        if (cn != null) {
            try {
                cn.close();
                System.out.println("Conexión cerrada");
            } catch (SQLException e) {
                System.out.println(
                        "Error al cerrar la conexión: "
                        + e.getMessage()
                );
            }
        }
    }
}