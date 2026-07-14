<%@page contentType="text/html" pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Recuperar contrasena - FactuStart</title>
    <link rel="stylesheet" href="css/login.css?v=83">
</head>

<body>

<div class="login-container">
    <div class="login-card">
        <div class="login-header">
            <div class="icono">FS</div>
            <h2>Recuperar contrasena</h2>
            <p>Enviaremos un enlace a tu correo</p>
        </div>

        <form action="RecuperarPasswordServlet" method="post" class="login-form">
            <label>Correo electronico</label>
            <input type="email" name="email" placeholder="tu@email.com" required>

            <% if (request.getParameter("enviado") != null) { %>
                <p class="ok">Si el correo existe y esta activo, recibiras un enlace de recuperacion.</p>
            <% } %>

            <button type="submit" class="btn-login">Enviar enlace</button>
            <a href="login.jsp" class="btn-registro">Volver al login</a>
        </form>
    </div>
</div>

</body>
</html>
