package dao;

import config.Conexion;
import modelo.Usuario;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;

public class UsuarioDAO {

    Conexion conexion = new Conexion();
    Connection cn;
    PreparedStatement ps;
    ResultSet rs;

    public UsuarioDAO() {
        asegurarColumnasVerificacion();
    }

    public Usuario validarLogin(String email, String password) {

        Usuario usuario = null;

        String sql = "SELECT * FROM usuario WHERE email = ? AND password_hash = ? AND estado = 'ACTIVO'";

        try {
            cn = conexion.conectar();

            if (cn == null) {
                System.out.println("ERROR: La conexion es NULL");
                return null;
            }

            ps = cn.prepareStatement(sql);
            ps.setString(1, email.trim());
            ps.setString(2, password.trim());

            rs = ps.executeQuery();

            if (rs.next()) {
                usuario = new Usuario();

                usuario.setIdUsuario(rs.getInt("id_usuario"));
                usuario.setNombreCompleto(rs.getString("nombre_completo"));
                usuario.setEmail(rs.getString("email"));
                usuario.setPasswordHash(rs.getString("password_hash"));
                usuario.setRol(rs.getString("rol"));
                usuario.setEstado(rs.getString("estado"));

                System.out.println("USUARIO ENCONTRADO: " + usuario.getEmail());
            } else {
                System.out.println("USUARIO NO ENCONTRADO");
            }

        } catch (Exception e) {
            System.out.println("ERROR LOGIN: " + e.getMessage());
            e.printStackTrace();
        }

        return usuario;
    }

    public boolean registrar(Usuario usuario) {

        String sql = "INSERT INTO usuario(nombre_completo, email, password_hash, rol, estado) VALUES (?, ?, ?, ?, ?)";

        try {
            cn = conexion.conectar();

            if (cn == null) {
                System.out.println("ERROR: La conexion es NULL");
                return false;
            }

            ps = cn.prepareStatement(sql);

            ps.setString(1, usuario.getNombreCompleto());
            ps.setString(2, usuario.getEmail());
            ps.setString(3, usuario.getPasswordHash());
            ps.setString(4, usuario.getRol());
            ps.setString(5, usuario.getEstado());

            ps.executeUpdate();

            return true;

        } catch (Exception e) {
            System.out.println("ERROR REGISTRO: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    public boolean existeEmail(String email) {

        String sql = "SELECT id_usuario FROM usuario WHERE email = ?";

        try {
            cn = conexion.conectar();

            if (cn == null) {
                System.out.println("ERROR: La conexion es NULL");
                return true;
            }

            ps = cn.prepareStatement(sql);
            ps.setString(1, email.trim());

            rs = ps.executeQuery();

            return rs.next();

        } catch (Exception e) {
            System.out.println("ERROR existeEmail: " + e.getMessage());
            e.printStackTrace();
            return true;
        }
    }

    public int registrarYObtenerId(Usuario usuario) {

        int idGenerado = 0;
        String sql = "INSERT INTO usuario(nombre_completo, email, password_hash, rol, estado) VALUES (?, ?, ?, ?, ?)";

        try {
            cn = conexion.conectar();

            if (cn == null) {
                System.out.println("ERROR: La conexion es NULL");
                return 0;
            }

            ps = cn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, usuario.getNombreCompleto());
            ps.setString(2, usuario.getEmail());
            ps.setString(3, usuario.getPasswordHash());
            ps.setString(4, usuario.getRol());
            ps.setString(5, usuario.getEstado());

            ps.executeUpdate();
            rs = ps.getGeneratedKeys();

            if (rs.next()) {
                idGenerado = rs.getInt(1);
            }

        } catch (Exception e) {
            System.out.println("ERROR REGISTRO CON ID: " + e.getMessage());
            e.printStackTrace();
        }

        return idGenerado;
    }

    public boolean validarPassword(int idUsuario, String password) {

        String sql = "SELECT id_usuario FROM usuario WHERE id_usuario = ? AND password_hash = ? AND estado = 'ACTIVO'";

        try {
            cn = conexion.conectar();

            if (cn == null) {
                return false;
            }

            ps = cn.prepareStatement(sql);
            ps.setInt(1, idUsuario);
            ps.setString(2, password == null ? "" : password.trim());

            rs = ps.executeQuery();

            return rs.next();

        } catch (Exception e) {
            System.out.println("ERROR validarPassword: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    public boolean guardarTokenActivacion(int idUsuario, String token) {
        String sql = "UPDATE usuario SET token_activacion = ? WHERE id_usuario = ?";
        return ejecutarActualizacionToken(sql, token, idUsuario);
    }

    public boolean activarCuenta(String token) {
        String sql = "UPDATE usuario SET estado = 'ACTIVO', token_activacion = NULL "
                + "WHERE token_activacion = ? AND estado = 'PENDIENTE'";

        try {
            cn = conexion.conectar();
            ps = cn.prepareStatement(sql);
            ps.setString(1, token);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("ERROR activarCuenta: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    public Usuario buscarPorEmail(String email) {
        Usuario usuario = null;
        String sql = "SELECT * FROM usuario WHERE email = ? LIMIT 1";

        try {
            cn = conexion.conectar();
            ps = cn.prepareStatement(sql);
            ps.setString(1, email == null ? "" : email.trim());
            rs = ps.executeQuery();

            if (rs.next()) {
                usuario = llenarUsuario(rs);
            }

        } catch (Exception e) {
            System.out.println("ERROR buscarPorEmail: " + e.getMessage());
            e.printStackTrace();
        }

        return usuario;
    }

    public boolean guardarTokenRecuperacion(int idUsuario, String token) {
        String sql = "UPDATE usuario SET token_recuperacion = ?, token_recuperacion_expira = DATE_ADD(NOW(), INTERVAL 1 HOUR) "
                + "WHERE id_usuario = ?";
        return ejecutarActualizacionToken(sql, token, idUsuario);
    }

    public Usuario buscarPorTokenRecuperacion(String token) {
        Usuario usuario = null;
        String sql = "SELECT * FROM usuario WHERE token_recuperacion = ? "
                + "AND token_recuperacion_expira >= NOW() AND estado = 'ACTIVO' LIMIT 1";

        try {
            cn = conexion.conectar();
            ps = cn.prepareStatement(sql);
            ps.setString(1, token);
            rs = ps.executeQuery();

            if (rs.next()) {
                usuario = llenarUsuario(rs);
            }

        } catch (Exception e) {
            System.out.println("ERROR buscarPorTokenRecuperacion: " + e.getMessage());
            e.printStackTrace();
        }

        return usuario;
    }

    public boolean actualizarPasswordConToken(String token, String nuevoPassword) {
        String sql = "UPDATE usuario SET password_hash = ?, token_recuperacion = NULL, token_recuperacion_expira = NULL "
                + "WHERE token_recuperacion = ? AND token_recuperacion_expira >= NOW() AND estado = 'ACTIVO'";

        try {
            cn = conexion.conectar();
            ps = cn.prepareStatement(sql);
            ps.setString(1, nuevoPassword);
            ps.setString(2, token);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("ERROR actualizarPasswordConToken: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    private boolean ejecutarActualizacionToken(String sql, String token, int idUsuario) {
        try {
            cn = conexion.conectar();
            ps = cn.prepareStatement(sql);
            ps.setString(1, token);
            ps.setInt(2, idUsuario);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            System.out.println("ERROR guardar token: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    private Usuario llenarUsuario(ResultSet rs) throws Exception {
        Usuario usuario = new Usuario();
        usuario.setIdUsuario(rs.getInt("id_usuario"));
        usuario.setNombreCompleto(rs.getString("nombre_completo"));
        usuario.setEmail(rs.getString("email"));
        usuario.setPasswordHash(rs.getString("password_hash"));
        usuario.setRol(rs.getString("rol"));
        usuario.setEstado(rs.getString("estado"));
        return usuario;
    }

    private void asegurarColumnasVerificacion() {
        agregarColumnaSiNoExiste("token_activacion", "VARCHAR(120) NULL");
        agregarColumnaSiNoExiste("token_recuperacion", "VARCHAR(120) NULL");
        agregarColumnaSiNoExiste("token_recuperacion_expira", "DATETIME NULL");
    }

    private void agregarColumnaSiNoExiste(String columna, String definicion) {
        String existe = "SELECT COUNT(*) AS total FROM INFORMATION_SCHEMA.COLUMNS "
                + "WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'usuario' AND COLUMN_NAME = ?";
        String alter = "ALTER TABLE usuario ADD COLUMN " + columna + " " + definicion;

        try {
            cn = conexion.conectar();
            ps = cn.prepareStatement(existe);
            ps.setString(1, columna);
            rs = ps.executeQuery();

            if (rs.next() && rs.getInt("total") == 0) {
                try (Statement st = cn.createStatement()) {
                    st.executeUpdate(alter);
                }
            }

        } catch (Exception e) {
            System.out.println("No se pudo asegurar columna " + columna + ": " + e.getMessage());
        }
    }
}
