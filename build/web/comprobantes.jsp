<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="modelo.Usuario"%>

<%
    Usuario usuario = (Usuario) session.getAttribute("usuario");

    if (usuario == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Emitir Comprobante</title>
    <link rel="stylesheet" href="css/estilos.css?v=5">
</head>

<body>

<div class="sidebar">
    <div class="logo">
        Facturación<br>
        <small>RED SOLUCIONES</small>
    </div>

    <div class="menu">
        <a href="dashboard.jsp">Dashboard</a>
        <a href="comprobantes.jsp" class="activo">Emitir comprobante</a>
        <a href="historial.jsp">Historial</a>
        <a href="reportes.jsp">Reportes</a>
        <a href="sunat.jsp">SUNAT</a>
        <a href="configuracion.jsp">Configuración</a>
    </div>
</div>

<div class="contenido">

    <div class="header">
        <div>
            <h2>Emitir comprobante</h2>
            <p>Genera boletas o facturas electrónicas</p>
        </div>

        <div>
            Usuario<br>
            <strong><%= usuario.getEmail() %></strong>
        </div>
    </div>

    <% if (request.getParameter("exito") != null) { %>
        <div class="mensaje-exito">
            Comprobante emitido correctamente:
            <strong><%= request.getParameter("serie") %>-<%= request.getParameter("numero") %></strong>
        </div>
    <% } %>

    <% if (request.getParameter("error") != null) { %>
        <div class="mensaje-error">
            No se pudo emitir el comprobante. Verifica documentos y detalle.
        </div>
    <% } %>

    <div class="tabs">
        <button type="button" class="tab-btn activo-tab" onclick="mostrarTab('boleta', this)">Boleta</button>
        <button type="button" class="tab-btn" onclick="mostrarTab('factura', this)">Factura</button>
    </div>

    <!-- BOLETA -->
    <div id="boleta" class="tab-content">

        <form action="ComprobanteServlet" method="post" target="_blank" onsubmit="return validarBoleta()">

            <input type="hidden" name="tipoComprobante" value="BOLETA">

            <div class="card-form">
                <h3>Emitir boleta</h3>

                <h4>Datos del cliente</h4>

                <div class="form-row">
                    <div>
                        <label>Nombre del cliente</label>
                        <input type="text" name="nombreCliente" placeholder="Juan Pérez" required>
                    </div>

                    <div>
                        <label>DNI</label>
                        <input type="text" id="documentoCliente" name="documentoCliente" placeholder="12345678"
                               maxlength="8" inputmode="numeric" pattern="[0-9]{8}" autocomplete="off"
                               onblur="autollenarCliente('DNI')" required>
                    </div>
                </div>

                <div class="cabecera-productos">
                    <h4>Productos/Servicios</h4>

                    <button type="button"
                            class="btn-agregar"
                            onclick="agregarFilaBoleta()">
                        + Agregar
                    </button>
                </div>

                <table class="tabla-comprobante">
                    <thead>
                        <tr>
                            <th>Descripción</th>
                            <th>Cantidad</th>
                            <th>Precio Unit.</th>
                            <th>Subtotal</th>
                            <th>Quitar</th>
                        </tr>
                    </thead>

                    <tbody id="detalleBoleta">
                        <tr>
                            <td>
                                <input type="text"
                                       name="descripcion"
                                       placeholder="Producto o servicio"
                                       required>
                            </td>

                            <td>
                                <input type="number"
                                       name="cantidad"
                                       value="1"
                                       min="1"
                                       oninput="calcularBoleta()"
                                       required>
                            </td>

                            <td>
                                <input type="number"
                                       name="precio"
                                       value="0"
                                       min="0"
                                       step="0.01"
                                       oninput="calcularBoleta()"
                                       required>
                            </td>

                            <td class="subtotal-boleta">S/ 0.00</td>

                            <td>
                                <button type="button"
                                        class="btn-quitar"
                                        onclick="eliminarFila(this); calcularBoleta();">
                                    X
                                </button>
                            </td>
                        </tr>
                    </tbody>
                </table>

                <div class="total-box">
                    <span>Total</span>
                    <strong id="totalBoleta">S/ 0.00</strong>
                </div>

                <div class="botones-comprobante">
                    <button type="submit" class="btn-dark">
                        Emitir comprobante
                    </button>

                </div>
                <p class="texto-ayuda">Primero emite el comprobante. Luego podras enviarlo a SUNAT desde el comprobante generado o el historial.</p>
            </div>

        </form>

    </div>

    <!-- FACTURA -->
    <div id="factura" class="tab-content oculto">

        <form action="ComprobanteServlet" method="post" target="_blank" onsubmit="return validarFactura()">

            <input type="hidden" name="tipoComprobante" value="FACTURA">

            <div class="factura-layout">

                <div class="factura-main">

                    <h2 class="titulo-factura">Emitir factura electrónica</h2>

                    <div class="card-form">
                        <h4>Datos del Cliente</h4>

                        <label>Razón Social</label>
                        <input type="text"
                               name="razonSocialCliente"
                               placeholder="Nombre completo o razón social del cliente"
                               required>

                        <div class="form-row">
                            <div>
                                <label>RUC</label>
                                <input type="text"
                                       id="rucCliente"
                                       name="rucCliente"
                                       placeholder="20123456789"
                                       maxlength="11"
                                       inputmode="numeric"
                                       pattern="[0-9]{11}"
                                       autocomplete="off"
                                       onblur="autollenarCliente('RUC')"
                                       required>
                            </div>

                            <div>
                                <label>Dirección Fiscal</label>
                                <input type="text"
                                       name="direccionFiscalCliente"
                                       placeholder="Av. Principal 123, Lima"
                                       required>
                            </div>
                        </div>
                    </div>

                    <div class="card-form">

                        <div class="cabecera-productos">
                            <h4>Detalle de Productos/Servicios</h4>

                            <button type="button"
                                    class="btn-agregar"
                                    onclick="agregarFilaFactura()">
                                + Agregar
                            </button>
                        </div>

                        <table class="tabla-comprobante">
                            <thead>
                                <tr>
                                    <th>Descripción</th>
                                    <th>Cantidad</th>
                                    <th>Precio Unit.</th>
                                    <th>Subtotal</th>
                                    <th>Quitar</th>
                                </tr>
                            </thead>

                            <tbody id="detalleFactura">
                                <tr>
                                    <td>
                                        <input type="text"
                                               name="descripcion"
                                               placeholder="Descripción del producto o servicio"
                                               required>
                                    </td>

                                    <td>
                                        <input type="number"
                                               name="cantidad"
                                               value="1"
                                               min="1"
                                               oninput="calcularFactura()"
                                               required>
                                    </td>

                                    <td>
                                        <input type="number"
                                               name="precio"
                                               value="0"
                                               min="0"
                                               step="0.01"
                                               oninput="calcularFactura()"
                                               required>
                                    </td>

                                    <td class="subtotal-factura">S/ 0.00</td>

                                    <td>
                                        <button type="button"
                                                class="btn-quitar"
                                                onclick="eliminarFila(this); calcularFactura();">
                                            X
                                        </button>
                                    </td>
                                </tr>
                            </tbody>
                        </table>
                    </div>

                </div>

                <div class="resumen-lateral">
                    <h4>Resumen</h4>

                    <p>Subtotal <strong id="subtotalFactura">S/ 0.00</strong></p>
                    <p>IGV (18%) <strong id="igvFactura">S/ 0.00</strong></p>
                    <p class="total-final">Total <strong id="totalFactura">S/ 0.00</strong></p>

                    <button type="submit" class="btn-turquesa">
                        Emitir factura
                    </button>

                    <p class="texto-ayuda">Primero emite la factura. Luego podras enviarla a SUNAT desde el comprobante generado o el historial.</p>
                </div>

            </div>

        </form>

    </div>

</div>

<script>
    function mostrarTab(tab, boton) {
        document.getElementById("boleta").classList.add("oculto");
        document.getElementById("factura").classList.add("oculto");

        document.getElementById(tab).classList.remove("oculto");

        const botones = document.querySelectorAll(".tab-btn");
        botones.forEach(b => b.classList.remove("activo-tab"));

        boton.classList.add("activo-tab");
    }

    function agregarFilaBoleta() {
        let fila = `
            <tr>
                <td><input type="text" name="descripcion" placeholder="Producto o servicio" required></td>
                <td><input type="number" name="cantidad" value="1" min="1" oninput="calcularBoleta()" required></td>
                <td><input type="number" name="precio" value="0" min="0" step="0.01" oninput="calcularBoleta()" required></td>
                <td class="subtotal-boleta">S/ 0.00</td>
                <td>
                    <button type="button" class="btn-quitar" onclick="eliminarFila(this); calcularBoleta();">
                        X
                    </button>
                </td>
            </tr>
        `;

        document.getElementById("detalleBoleta").insertAdjacentHTML("beforeend", fila);
        calcularBoleta();
    }

    function agregarFilaFactura() {
        let fila = `
            <tr>
                <td><input type="text" name="descripcion" placeholder="Descripción del producto o servicio" required></td>
                <td><input type="number" name="cantidad" value="1" min="1" oninput="calcularFactura()" required></td>
                <td><input type="number" name="precio" value="0" min="0" step="0.01" oninput="calcularFactura()" required></td>
                <td class="subtotal-factura">S/ 0.00</td>
                <td>
                    <button type="button" class="btn-quitar" onclick="eliminarFila(this); calcularFactura();">
                        X
                    </button>
                </td>
            </tr>
        `;

        document.getElementById("detalleFactura").insertAdjacentHTML("beforeend", fila);
        calcularFactura();
    }

    function eliminarFila(boton) {
        boton.closest("tr").remove();
    }

    function limpiarNumeros(input) {
        input.value = input.value.replace(/\D/g, "");
    }

    function validarBoleta() {
        const dni = document.getElementById("documentoCliente").value;

        if (!/^\d{8}$/.test(dni)) {
            alert("El DNI debe contener exactamente 8 numeros.");
            return false;
        }

        return true;
    }

    function validarFactura() {
        const ruc = document.getElementById("rucCliente").value;

        if (!/^\d{11}$/.test(ruc)) {
            alert("El RUC debe contener exactamente 11 numeros.");
            return false;
        }

        return true;
    }

    function autollenarCliente(tipo) {
        const documentoInput = tipo === "RUC"
                ? document.getElementById("rucCliente")
                : document.getElementById("documentoCliente");
        const documento = documentoInput.value;
        const longitud = tipo === "RUC" ? 11 : 8;

        if (!new RegExp("^\\d{" + longitud + "}$").test(documento)) {
            return;
        }

        fetch("ClienteConsultaServlet?tipo=" + encodeURIComponent(tipo) + "&documento=" + encodeURIComponent(documento))
            .then(response => response.json())
            .then(data => {
                if (!data.encontrado) {
                    return;
                }

                if (tipo === "RUC") {
                    const razon = document.querySelector("input[name='razonSocialCliente']");
                    const direccion = document.querySelector("input[name='direccionFiscalCliente']");
                    if (razon && data.nombre) {
                        razon.value = data.nombre;
                    }
                    if (direccion && data.direccion) {
                        direccion.value = data.direccion;
                    }
                } else {
                    const nombre = document.querySelector("input[name='nombreCliente']");
                    if (nombre && data.nombre) {
                        nombre.value = data.nombre;
                    }
                }
            })
            .catch(() => {});
    }

    function calcularBoleta() {
        let total = 0;
        let filas = document.querySelectorAll("#detalleBoleta tr");

        filas.forEach(fila => {
            let cantidad = parseFloat(fila.children[1].querySelector("input").value) || 0;
            let precio = parseFloat(fila.children[2].querySelector("input").value) || 0;
            let subtotal = cantidad * precio;

            fila.children[3].innerText = "S/ " + subtotal.toFixed(2);
            total += subtotal;
        });

        document.getElementById("totalBoleta").innerText = "S/ " + total.toFixed(2);
    }

    function calcularFactura() {
        let subtotalGeneral = 0;
        let filas = document.querySelectorAll("#detalleFactura tr");

        filas.forEach(fila => {
            let cantidad = parseFloat(fila.children[1].querySelector("input").value) || 0;
            let precio = parseFloat(fila.children[2].querySelector("input").value) || 0;
            let subtotal = cantidad * precio;

            fila.children[3].innerText = "S/ " + subtotal.toFixed(2);
            subtotalGeneral += subtotal;
        });

        let igv = subtotalGeneral * 0.18;
        let total = subtotalGeneral + igv;

        document.getElementById("subtotalFactura").innerText = "S/ " + subtotalGeneral.toFixed(2);
        document.getElementById("igvFactura").innerText = "S/ " + igv.toFixed(2);
        document.getElementById("totalFactura").innerText = "S/ " + total.toFixed(2);
    }

    window.onload = function() {
        calcularBoleta();
        calcularFactura();
        document.getElementById("documentoCliente").addEventListener("input", function () {
            limpiarNumeros(this);
        });
        document.getElementById("rucCliente").addEventListener("input", function () {
            limpiarNumeros(this);
        });
    };
</script>

</body>
</html>
