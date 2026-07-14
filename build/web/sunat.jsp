<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="dao.ComprobanteDAO"%>
<%@page import="dao.NegocioDAO"%>
<%@page import="modelo.Comprobante"%>
<%@page import="modelo.Negocio"%>
<%@page import="modelo.Usuario"%>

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

    ComprobanteDAO comprobanteDAO = new ComprobanteDAO();
    List<Comprobante> enviados = comprobanteDAO.listarEnviadosSunatPorNegocio(negocio.getIdNegocio());
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Comprobantes enviados a SUNAT</title>
    <link rel="stylesheet" href="css/estilos.css?v=84">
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
        <a href="sunat.jsp" class="activo">SUNAT</a>
        <a href="configuracion.jsp">Configuracion</a>
    </div>
</div>

<div class="contenido">

    <div class="header">
        <div>
            <h1>SUNAT</h1>
            <p>Comprobantes marcados como enviados a SUNAT.</p>
        </div>

        <div>
            Usuario<br>
            <strong><%= usuario.getEmail() %></strong>
        </div>
    </div>

    <div class="tabla-historial-card">
        <table class="tabla-historial">
            <thead>
                <tr>
                    <th>NUMERO</th>
                    <th>TIPO</th>
                    <th>FECHA EMISION</th>
                    <th>FECHA ENVIO SUNAT</th>
                    <th>MONTO</th>
                    <th>ESTADO SUNAT</th>
                    <th>ACCIONES</th>
                </tr>
            </thead>

            <tbody>
            <% if (enviados.isEmpty()) { %>
                <tr>
                    <td colspan="7">Aun no hay comprobantes enviados a SUNAT.</td>
                </tr>
            <% } %>

            <% for (Comprobante c : enviados) { %>
                <tr>
                    <td><strong><%= c.getSerie() %>-<%= c.getNumero() %></strong></td>
                    <td><%= c.getTipoComprobante() %></td>
                    <td><%= c.getFechaEmision() %></td>
                    <td><%= c.getFechaEnvioSunat() != null ? c.getFechaEnvioSunat() : "" %></td>
                    <td>S/ <%= String.format("%.2f", c.getTotal()) %></td>
                    <td><span class="estado enviado">ENVIADO</span></td>
                    <td class="acciones-tabla">
                        <a href="verComprobante.jsp?id=<%= c.getIdComprobante() %>" target="_blank" rel="noopener">Ver</a>
                        <a href="verComprobante.jsp?id=<%= c.getIdComprobante() %>&imprimir=1" target="_blank" rel="noopener">PDF</a>
                    </td>
                </tr>
            <% } %>
            </tbody>
        </table>

        <div class="pie-tabla">
            <span>Total enviados a SUNAT: <%= enviados.size() %></span>
            <span>Solo aparecen los comprobantes enviados desde Historial o desde el comprobante generado.</span>
        </div>
    </div>

</div>

</body>
</html>
