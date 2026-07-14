<%@page contentType="text/html" pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Reenviar activacion - FactuStart</title>
    <link rel="stylesheet" href="css/login.css?v=84">
</head>

<body>

<div class="login-container">
    <div class="login-card">
        <div class="login-header">
            <div class="icono">FS</div>
            <h2>Activar cuenta</h2>
            <p>Reenviaremos el enlace de activacion</p>
        </div>

        <form action="ReenviarActivacionServlet" method="post" class="login-form">
            <label>Correo electronico</label>
            <input type="email"
                   name="email"
                   placeholder="tu@email.com"
                   value="<%= request.getParameter("email") != null ? request.getParameter("email") : "" %>"
                   required>

            <% if (request.getParameter("enviado") != null) { %>
                <p class="ok">Enlace enviado. Revisa tu bandeja de entrada y spam.</p>
            <% } else if ("correo".equals(request.getParameter("error"))) { %>
                <p class="error">No se pudo enviar el correo. Revisa la configuracion SMTP del servidor.</p>
            <% } else if ("noexiste".equals(request.getParameter("error"))) { %>
                <p class="error">No encontramos una cuenta con ese correo.</p>
            <% } else if ("estado".equals(request.getParameter("error"))) { %>
                <p class="error">La cuenta no esta pendiente de activacion.</p>
            <% } %>

            <button type="submit" class="btn-login">Reenviar activacion</button>
            <a href="login.jsp" class="btn-registro">Volver al login</a>
        </form>
    </div>
</div>

</body>
</html>
