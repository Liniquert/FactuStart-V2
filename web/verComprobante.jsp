<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="modelo.Comprobante"%>
<%@page import="modelo.DetalleComprobante"%>
<%@page import="modelo.Negocio"%>
<%@page import="modelo.Usuario"%>
<%@page import="modelo.Cliente"%>
<%@page import="dao.ComprobanteDAO"%>
<%@page import="dao.DetalleComprobanteDAO"%>
<%@page import="dao.NegocioDAO"%>
<%@page import="dao.ClienteDAO"%>
<%@page import="java.util.List"%>
<%@page import="util.UploadPathUtil"%>

<%
    Usuario usuario = (Usuario) session.getAttribute("usuario");

    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    int id = Integer.parseInt(request.getParameter("id"));

    ComprobanteDAO dao = new ComprobanteDAO();
    Comprobante c = dao.buscarPorId(id);

    if (c == null) {
        response.sendRedirect("historial.jsp");
        return;
    }

    NegocioDAO negocioDAO = new NegocioDAO();
    Negocio negocio = negocioDAO.buscarPorId(c.getIdNegocio());

    ClienteDAO clienteDAO = new ClienteDAO();
    Cliente cliente = clienteDAO.buscarPorId(c.getIdCliente());

    DetalleComprobanteDAO detalleDAO = new DetalleComprobanteDAO();
    List<DetalleComprobante> detalles = detalleDAO.listarPorComprobante(id);

    boolean tieneLogo = UploadPathUtil.logoExiste(c.getIdNegocio());
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title><%= c.getTipoComprobante() %> <%= c.getSerie() %>-<%= c.getNumero() %></title>
    <link rel="stylesheet" href="css/estilos.css?v=80">
</head>

<body class="body-comprobante">

<div class="comprobante-shell">

    <div class="comprobante-paper">
        <div class="comprobante-top">
            <div class="emisor-brand">
                <div class="logo-comprobante">
                    <% if (tieneLogo) { %>
                        <img src="LogoServlet?idNegocio=<%= c.getIdNegocio() %>" alt="Logo de empresa">
                    <% } else { %>
                        <span>FS</span>
                    <% } %>
                </div>

                <% if (negocio != null) { %>
                    <div>
                        <h2><%= negocio.getRazonSocial() %></h2>
                        <p>RUC <%= negocio.getRuc() %></p>
                        <p><%= negocio.getDireccionFiscal() %></p>
                        <p><%= negocio.getCorreoContacto() %> | <%= negocio.getTelefono() %></p>
                    </div>
                <% } %>
            </div>

            <div class="comprobante-box">
                <strong><%= c.getTipoComprobante() %> ELECTRONICA</strong>
                <span><%= c.getSerie() %>-<%= c.getNumero() %></span>
            </div>
        </div>

        <div class="comprobante-info-grid">
            <section>
                <h3>Cliente</h3>
                <% if (cliente != null) { %>
                    <p><strong><%= cliente.getRazonSocialNombre() %></strong></p>
                    <p><%= cliente.getTipoDocumento() %>: <%= cliente.getNumeroDocumento() %></p>
                    <% if (cliente.getDireccion() != null && !cliente.getDireccion().isEmpty()) { %>
                        <p><%= cliente.getDireccion() %></p>
                    <% } %>
                <% } else { %>
                    <p>No se encontraron datos del cliente.</p>
                <% } %>
            </section>

            <section>
                <h3>Operacion</h3>
                <p><strong>Fecha:</strong> <%= c.getFechaEmision() %></p>
                <p><strong>Moneda:</strong> <%= c.getMoneda() %></p>
                <p><strong>Pago:</strong> <%= c.getFormaPago() %></p>
                <p><strong>Estado:</strong> <%= c.getEstado() %></p>
            </section>
        </div>

        <table class="tabla-comprobante comprobante-detalle">
            <thead>
                <tr>
                    <th>Descripcion</th>
                    <th>Cantidad</th>
                    <th>Precio unit.</th>
                    <th>Descuento</th>
                    <th>Subtotal</th>
                </tr>
            </thead>

            <tbody>
            <% for (DetalleComprobante d : detalles) { %>
                <tr>
                    <td><%= d.getDescripcion() %></td>
                    <td><%= d.getCantidad() %></td>
                    <td>S/ <%= String.format("%.2f", d.getPrecioUnitario()) %></td>
                    <td>S/ <%= String.format("%.2f", d.getDescuento()) %></td>
                    <td>S/ <%= String.format("%.2f", d.getSubtotal()) %></td>
                </tr>
            <% } %>
            </tbody>
        </table>

        <div class="comprobante-bottom">
            <div class="nota-comprobante">
                <strong>Observacion</strong>
                <p><%= c.getObservacion() %></p>
            </div>

            <div class="totales-comprobante">
                <p><span>Subtotal</span><strong>S/ <%= String.format("%.2f", c.getSubtotal()) %></strong></p>
                <p><span>IGV</span><strong>S/ <%= String.format("%.2f", c.getIgv()) %></strong></p>
                <p class="total"><span>Total</span><strong>S/ <%= String.format("%.2f", c.getTotal()) %></strong></p>
            </div>
        </div>
    </div>

    <div class="acciones-comprobante">
        <a href="historial.jsp" class="btn-link">Volver</a>
        <% if ("ENVIADO".equals(c.getEstadoSunat())) { %>
            <span class="estado enviado">Enviado a SUNAT</span>
        <% } else { %>
            <form action="EnviarSunatServlet" method="post" class="form-inline" onsubmit="return confirm('Enviar este comprobante a SUNAT?');">
                <input type="hidden" name="id" value="<%= c.getIdComprobante() %>">
                <input type="hidden" name="volver" value="ver">
                <button type="submit" class="btn-green">Enviar a SUNAT</button>
            </form>
        <% } %>
        <button onclick="window.print()" class="btn-dark">Descargar / Imprimir PDF</button>
    </div>

</div>

<% if (request.getParameter("imprimir") != null) { %>
<script>
    window.onload = function () {
        window.print();
    };
</script>
<% } %>

</body>
</html>
