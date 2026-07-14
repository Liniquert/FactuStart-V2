<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="dao.ComprobanteDAO"%>
<%@page import="dao.NegocioDAO"%>
<%@page import="modelo.Usuario"%>
<%@page import="modelo.Negocio"%>
<%@page import="java.util.Map"%>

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

    int idNegocio = negocio.getIdNegocio();
    ComprobanteDAO dao = new ComprobanteDAO();

    double ingresos = dao.obtenerIngresosTotalesPorNegocio(idNegocio);
    int comprobantes = dao.obtenerTotalComprobantesPorNegocio(idNegocio);
    int boletas = dao.obtenerTotalPorTipoPorNegocio("BOLETA", idNegocio);
    int facturas = dao.obtenerTotalPorTipoPorNegocio("FACTURA", idNegocio);
    double igv = dao.obtenerIGVTotalPorNegocio(idNegocio);

    Map<String, Double> ventas7Dias = dao.obtenerVentasUltimos7DiasPorNegocio(idNegocio);
    Map<String, Integer> comprobantes7Dias = dao.obtenerComprobantesUltimos7DiasPorNegocio(idNegocio);

    String labelsVentas = "";
    String datosVentas = "";

    for (Map.Entry<String, Double> entry : ventas7Dias.entrySet()) {
        labelsVentas += "'" + entry.getKey() + "',";
        datosVentas += entry.getValue() + ",";
    }

    String labelsComprobantes = "";
    String datosComprobantes = "";

    for (Map.Entry<String, Integer> entry : comprobantes7Dias.entrySet()) {
        labelsComprobantes += "'" + entry.getKey() + "',";
        datosComprobantes += entry.getValue() + ",";
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Reportes de Ventas</title>
    <link rel="stylesheet" href="css/estilos.css?v=80">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>

    <style>
        .reporte-grid{
            display:grid;
            grid-template-columns:repeat(4,1fr);
            gap:16px;
            margin-bottom:18px;
        }

        .reporte-card,
        .grafico-card,
        .contenedor-tabla{
            background:white;
            border:1px solid #e2e8f0;
            border-radius:8px;
            box-shadow:0 1px 4px rgba(15,23,42,.06);
        }

        .reporte-card{
            padding:18px;
        }

        .reporte-card h4{
            margin:0;
            color:#64748b;
            font-size:13px;
        }

        .reporte-card h2{
            margin:10px 0 0;
            color:#08142d;
            font-size:24px;
        }

        .grafico-grid{
            display:grid;
            grid-template-columns:1fr 1fr;
            gap:16px;
            margin-bottom:20px;
        }

        .grafico-card{
            padding:18px;
        }

        .grafico-card h3{
            margin:0 0 12px;
            color:#0f172a;
            font-size:16px;
        }

        .chart-box{
            height:260px;
            position:relative;
        }

        .contenedor-tabla{
            padding:20px;
        }

        .tabla-reportes{
            width:100%;
            border-collapse:collapse;
        }

        .tabla-reportes th{
            background:#08142d;
            color:white;
            padding:13px;
            text-align:left;
        }

        .tabla-reportes td{
            padding:13px;
            border-bottom:1px solid #e2e8f0;
        }

        @media (max-width:1000px){
            .reporte-grid,
            .grafico-grid{
                grid-template-columns:1fr 1fr;
            }
        }

        @media (max-width:720px){
            .reporte-grid,
            .grafico-grid{
                grid-template-columns:1fr;
            }
        }
    </style>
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
        <a href="reportes.jsp" class="activo">Reportes</a>
        <a href="sunat.jsp">SUNAT</a>
        <a href="configuracion.jsp">Configuracion</a>
    </div>
</div>

<div class="contenido">

    <h1>Reportes de Ventas</h1>
    <p>Resumen general del negocio</p>

    <div class="reporte-grid">
        <div class="reporte-card">
            <h4>Ingresos totales</h4>
            <h2>S/ <%= String.format("%.2f", ingresos) %></h2>
        </div>

        <div class="reporte-card">
            <h4>Comprobantes emitidos</h4>
            <h2><%= comprobantes %></h2>
        </div>

        <div class="reporte-card">
            <h4>Boletas</h4>
            <h2><%= boletas %></h2>
        </div>

        <div class="reporte-card">
            <h4>Facturas</h4>
            <h2><%= facturas %></h2>
        </div>
    </div>

    <div class="reporte-grid">
        <div class="reporte-card">
            <h4>IGV recaudado</h4>
            <h2>S/ <%= String.format("%.2f", igv) %></h2>
        </div>
    </div>

    <div class="grafico-grid">
        <div class="grafico-card">
            <h3>Ventas por dia - ultimos 7 dias</h3>
            <div class="chart-box">
                <canvas id="ventasChart"></canvas>
            </div>
        </div>

        <div class="grafico-card">
            <h3>Comprobantes emitidos - ultimos 7 dias</h3>
            <div class="chart-box">
                <canvas id="comprobantesChart"></canvas>
            </div>
        </div>
    </div>

    <div class="contenedor-tabla">
        <h3>Resumen</h3>

        <table class="tabla-reportes">
            <tr>
                <th>Indicador</th>
                <th>Valor</th>
            </tr>
            <tr>
                <td>Ingresos totales</td>
                <td>S/ <%= String.format("%.2f", ingresos) %></td>
            </tr>
            <tr>
                <td>Total comprobantes</td>
                <td><%= comprobantes %></td>
            </tr>
            <tr>
                <td>Boletas emitidas</td>
                <td><%= boletas %></td>
            </tr>
            <tr>
                <td>Facturas emitidas</td>
                <td><%= facturas %></td>
            </tr>
            <tr>
                <td>IGV recaudado</td>
                <td>S/ <%= String.format("%.2f", igv) %></td>
            </tr>
        </table>
    </div>

</div>

<script>
new Chart(document.getElementById('ventasChart'), {
    type: 'bar',
    data: {
        labels: [<%= labelsVentas %>],
        datasets: [{
            label: 'Ventas S/',
            data: [<%= datosVentas %>],
            backgroundColor: '#2563eb',
            borderRadius: 6,
            maxBarThickness: 36
        }]
    },
    options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
            legend: {display: false}
        },
        scales: {
            x: {grid: {display: false}},
            y: {beginAtZero: true, ticks: {precision: 0}}
        }
    }
});

new Chart(document.getElementById('comprobantesChart'), {
    type: 'line',
    data: {
        labels: [<%= labelsComprobantes %>],
        datasets: [{
            label: 'Comprobantes',
            data: [<%= datosComprobantes %>],
            tension: 0.35,
            borderColor: '#0f766e',
            backgroundColor: 'rgba(15,118,110,.12)',
            fill: true,
            pointRadius: 3,
            pointHoverRadius: 5
        }]
    },
    options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
            legend: {display: false}
        },
        scales: {
            x: {grid: {display: false}},
            y: {beginAtZero: true, ticks: {precision: 0}}
        }
    }
});
</script>

</body>
</html>
