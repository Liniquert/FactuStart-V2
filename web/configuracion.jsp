<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="dao.NegocioDAO"%>
<%@page import="modelo.Negocio"%>
<%@page import="modelo.Usuario"%>
<%@page import="util.UploadPathUtil"%>

<%
    Usuario usuario = (Usuario) session.getAttribute("usuario");

    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    NegocioDAO negocioDAO = new NegocioDAO();
    Negocio negocio = negocioDAO.buscarPorUsuario(usuario.getIdUsuario());

    if (negocio == null) {
        response.sendRedirect("configuracionInicial.jsp");
        return;
    }

    boolean tieneLogo = UploadPathUtil.logoExiste(negocio.getIdNegocio());
    String error = request.getParameter("error");
    String mensajeError = null;

    if ("ruc".equals(error)) {
        mensajeError = "El RUC ingresado no es valido. Debe tener 11 numeros y un digito verificador correcto.";
    } else if ("datos".equals(error)) {
        mensajeError = "Completa razon social, direccion fiscal, correo y telefono.";
    } else if ("telefono".equals(error)) {
        mensajeError = "El telefono debe contener solo numeros y tener entre 6 y 15 digitos.";
    } else if ("logo".equals(error)) {
        mensajeError = "El logo debe ser una imagen valida en formato PNG o JPG. Tambien puedes dejarlo vacio.";
    } else if ("password".equals(error)) {
        mensajeError = "La contrasena ingresada no coincide con el usuario actual. No se guardaron cambios.";
    } else if ("1".equals(error)) {
        mensajeError = "No se pudo guardar. Revisa que la base de datos este activa y que el RUC no este duplicado.";
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Configuracion</title>
    <link rel="stylesheet" href="css/estilos.css?v=70">
</head>

<body>

<div class="sidebar">
    <div class="logo">
        Facturacion<br>
        <small><%= negocio.getRazonSocial() %></small>
    </div>

    <div class="menu">
        <a href="dashboard.jsp">Dashboard</a>
        <a href="comprobantes.jsp">Emitir comprobante</a>
        <a href="historial.jsp">Historial</a>
        <a href="reportes.jsp">Reportes</a>
        <a href="sunat.jsp">SUNAT</a>
        <a href="configuracion.jsp" class="activo">Configuracion</a>
    </div>
</div>

<div class="contenido">

    <div class="header">
        <div>
            <h1>Configuracion</h1>
            <p>Datos de empresa, logo y cuenta actual.</p>
        </div>
    </div>

    <% if (request.getParameter("exito") != null) { %>
        <div class="mensaje-exito">Configuracion guardada correctamente.</div>
    <% } %>

    <% if (mensajeError != null) { %>
        <div class="mensaje-error"><%= mensajeError %></div>
    <% } %>

    <div class="config-grid">
        <div class="card-form">
            <h3>Datos del negocio</h3>

            <form action="NegocioServlet" method="post" enctype="multipart/form-data" onsubmit="return validarConfigNegocio()">
                <input type="hidden" name="accion" value="actualizar">

                <label>Razon social</label>
                <input type="text" name="razonSocial" value="<%= negocio.getRazonSocial() %>" required>

                <label>RUC</label>
                <input type="text" id="rucNegocio" name="ruc" value="<%= negocio.getRuc() %>"
                       maxlength="11" inputmode="numeric" pattern="[0-9]{11}" autocomplete="off" required>

                <label>Direccion fiscal</label>
                <input type="text" name="direccionFiscal" value="<%= negocio.getDireccionFiscal() %>" required>

                <div class="form-row">
                    <div>
                        <label>Correo de contacto</label>
                        <input type="email" name="correoContacto" value="<%= negocio.getCorreoContacto() %>" required>
                    </div>
                    <div>
                        <label>Telefono</label>
                        <input type="text" id="telefonoNegocio" name="telefono" value="<%= negocio.getTelefono() %>"
                               maxlength="15" inputmode="numeric" pattern="[0-9]*" required>
                    </div>
                </div>

                <label>Logo de la empresa</label>
                <input type="file" name="logoEmpresa" accept="image/*">
                <p class="texto-ayuda">Formatos recomendados: PNG o JPG. Se mostrara en boletas y facturas.</p>

                <label>Contrasena actual</label>
                <input type="password" name="passwordActual" autocomplete="current-password" required>
                <p class="texto-ayuda">Necesaria para confirmar cambios de empresa o logo.</p>

                <button type="submit" class="btn-dark">Guardar configuracion</button>
            </form>
        </div>

        <div class="card-form config-side">
            <h3>Logo actual</h3>

            <div class="logo-preview">
                <% if (tieneLogo) { %>
                    <img src="LogoServlet?idNegocio=<%= negocio.getIdNegocio() %>&v=<%= System.currentTimeMillis() %>" alt="Logo de empresa">
                <% } else { %>
                    <span>Sin logo</span>
                <% } %>
            </div>

            <h3>Cuenta actual</h3>
            <p><strong>Usuario:</strong><br><%= usuario.getEmail() %></p>

            <a href="CerrarSesionServlet"
               class="btn-cerrar"
               onclick="return confirm('Desea cerrar sesion?');">
                Cerrar sesion
            </a>
        </div>
    </div>

</div>

<script>
    function limpiarNumeros(input) {
        input.value = input.value.replace(/\D/g, "");
    }

    function validarConfigNegocio() {
        const ruc = document.getElementById("rucNegocio").value;
        const telefono = document.getElementById("telefonoNegocio").value;

        if (!/^\d{11}$/.test(ruc)) {
            alert("El RUC debe contener exactamente 11 numeros.");
            return false;
        }

        if (!rucValido(ruc)) {
            alert("El RUC ingresado no es valido. Revisa el numero o digito verificador.");
            return false;
        }

        if (!/^\d{6,15}$/.test(telefono)) {
            alert("El telefono debe contener solo numeros y tener entre 6 y 15 digitos.");
            return false;
        }

        return true;
    }

    function rucValido(ruc) {
        const factores = [5, 4, 3, 2, 7, 6, 5, 4, 3, 2];
        let suma = 0;

        for (let i = 0; i < factores.length; i++) {
            suma += parseInt(ruc.charAt(i), 10) * factores[i];
        }

        let digito = 11 - (suma % 11);
        if (digito === 10) {
            digito = 0;
        } else if (digito === 11) {
            digito = 1;
        }

        return digito === parseInt(ruc.charAt(10), 10);
    }

    document.getElementById("rucNegocio").addEventListener("input", function () {
        limpiarNumeros(this);
    });

    document.getElementById("telefonoNegocio").addEventListener("input", function () {
        limpiarNumeros(this);
    });
</script>

</body>
</html>
