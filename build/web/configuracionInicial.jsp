<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="modelo.Usuario"%>

<%
    Usuario usuario = (Usuario) session.getAttribute("usuario");

    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }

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
    } else if ("1".equals(error)) {
        mensajeError = "No se pudo guardar. Revisa que la base de datos este activa y que el RUC no este duplicado.";
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Configuracion Inicial - FactuStart</title>
    <link rel="stylesheet" href="css/estilos.css?v=81">
</head>

<body>

<div class="contenedor-config">

    <div class="card-config">

        <h2>Configura tu negocio</h2>
        <p>Registra los datos basicos de tu negocio para comenzar a emitir comprobantes.</p>

        <% if (mensajeError != null) { %>
            <div class="mensaje-error"><%= mensajeError %></div>
        <% } %>

        <form action="NegocioServlet" method="post" enctype="multipart/form-data" onsubmit="return validarNegocioInicial()">

            <label>Razon Social</label>
            <input type="text" name="razonSocial" required>

            <label>RUC</label>
            <input type="text" id="rucInicial" name="ruc" maxlength="11" inputmode="numeric" pattern="[0-9]{11}" required>

            <label>Direccion Fiscal</label>
            <input type="text" name="direccionFiscal" required>

            <label>Correo de Contacto</label>
            <input type="email" name="correoContacto" required>

            <label>Telefono</label>
            <input type="text" id="telefonoInicial" name="telefono" maxlength="15" inputmode="numeric" pattern="[0-9]*" required>

            <label>Logo de la empresa</label>
            <input type="file" name="logoEmpresa" accept="image/*">
            <p class="texto-ayuda">Opcional. Puedes agregarlo despues desde Configuracion.</p>

            <button type="submit">Guardar y continuar</button>

        </form>

    </div>

</div>

<script>
    function limpiarNumeros(input) {
        input.value = input.value.replace(/\D/g, "");
    }

    function validarNegocioInicial() {
        const ruc = document.getElementById("rucInicial").value;
        const telefono = document.getElementById("telefonoInicial").value;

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

    document.getElementById("rucInicial").addEventListener("input", function () {
        limpiarNumeros(this);
    });

    document.getElementById("telefonoInicial").addEventListener("input", function () {
        limpiarNumeros(this);
    });
</script>

</body>
</html>
