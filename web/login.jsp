<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>FactuStart - Login</title>
    <link rel="stylesheet" href="css/login.css?v=83">
</head>

<body>

<div class="login-container">
    <div class="login-card">
        <div class="login-header">
            <div class="icono">FS</div>
            <h2>Bienvenido</h2>
            <p>Ingresa tus credenciales para continuar</p>
        </div>

        <form action="LoginServlet" method="post" class="login-form">
            <label>Correo electronico</label>
            <input type="email" name="email" placeholder="tu@email.com" required>

            <label>Contrasena</label>
            <input type="password" name="password" placeholder="********" required>

            <div class="recuperar">
                <a href="recuperarPassword.jsp">Olvidaste tu contrasena?</a>
            </div>
            <div class="recuperar">
                <a href="reenviarActivacion.jsp">No recibiste el correo de activacion?</a>
            </div>

            <% if (request.getParameter("error") != null) { %>
                <p class="error">Correo, contrasena incorrecta o cuenta pendiente de activacion.</p>
            <% } else if ("pendiente".equals(request.getParameter("registro"))) { %>
                <p class="ok">Cuenta creada. Revisa tu correo para activarla.</p>
            <% } else if ("ok".equals(request.getParameter("activacion"))) { %>
                <p class="ok">Cuenta activada. Ya puedes iniciar sesion.</p>
            <% } else if ("invalida".equals(request.getParameter("activacion"))) { %>
                <p class="error">El enlace de activacion no es valido o ya fue usado.</p>
            <% } else if ("ok".equals(request.getParameter("recuperacion"))) { %>
                <p class="ok">Contrasena actualizada. Ya puedes iniciar sesion.</p>
            <% } else if ("invalida".equals(request.getParameter("recuperacion"))) { %>
                <p class="error">El enlace de recuperacion no es valido o vencio.</p>
            <% } %>

            <button type="submit" class="btn-login">Iniciar sesion</button>
            <a href="registro.jsp" class="btn-registro">Registrarme</a>
        </form>
    </div>

    <p class="footer-text">
        Tu informacion esta protegida con encriptacion de grado empresarial
    </p>
</div>

</body>
</html>
