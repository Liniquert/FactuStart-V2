<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    String token = request.getParameter("token");

    if (token == null || token.trim().isEmpty()) {
        response.sendRedirect("login.jsp?recuperacion=invalida");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Nueva contrasena - FactuStart</title>
    <link rel="stylesheet" href="css/login.css?v=83">
</head>

<body>

<div class="login-container">
    <div class="login-card">
        <div class="login-header">
            <div class="icono">FS</div>
            <h2>Nueva contrasena</h2>
            <p>Escribe y confirma tu nueva contrasena</p>
        </div>

        <form action="NuevaPasswordServlet" method="post" class="login-form">
            <input type="hidden" name="token" value="<%= token %>">

            <label>Nueva contrasena</label>
            <input type="password" name="password" minlength="6" required>

            <label>Confirmar contrasena</label>
            <input type="password" name="confirmar" minlength="6" required>

            <% if (request.getParameter("error") != null) { %>
                <p class="error">Las contrasenas deben coincidir y tener al menos 6 caracteres.</p>
            <% } %>

            <button type="submit" class="btn-login">Actualizar contrasena</button>
        </form>
    </div>
</div>

</body>
</html>
