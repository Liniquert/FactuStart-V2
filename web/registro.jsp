<%@page contentType="text/html" pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Registro - FactuStart</title>
    <link rel="stylesheet" href="css/login.css?v=83">
</head>

<body>

<div class="login-container">
    <div class="login-card">
        <div class="login-header">
            <div class="icono">FS</div>
            <h2>Crear cuenta</h2>
            <p>Te enviaremos un enlace para activar tu cuenta</p>
        </div>

        <form action="RegistroServlet" method="post" class="login-form">
            <label>Nombre completo</label>
            <input type="text" name="nombreCompleto" placeholder="Tu nombre completo" required>

            <label>Correo electronico</label>
            <input type="email" name="email" placeholder="tu@email.com" required>

            <label>Contrasena</label>
            <input type="password" name="password" placeholder="Minimo 6 caracteres" minlength="6" required>

            <% if ("email".equals(request.getParameter("error"))) { %>
                <p class="error">El correo ya esta registrado.</p>
            <% } else if ("correo".equals(request.getParameter("error"))) { %>
                <p class="error">La cuenta se creo, pero no se pudo enviar el correo de activacion. Revisa la configuracion SMTP.</p>
            <% } else if (request.getParameter("error") != null) { %>
                <p class="error">No se pudo crear la cuenta.</p>
            <% } %>

            <button type="submit" class="btn-login">Registrarme</button>
            <a href="reenviarActivacion.jsp" class="btn-registro">Reenviar activacion</a>
            <a href="login.jsp" class="btn-registro">Ya tengo cuenta</a>
        </form>
    </div>

    <p class="footer-text">
        Tu informacion esta protegida con encriptacion de grado empresarial
    </p>
</div>

</body>
</html>
