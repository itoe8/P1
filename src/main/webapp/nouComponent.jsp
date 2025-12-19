<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="dao.oracle.DAOComponentOracle, dao.oracle.DAOUnitatMesuraOracle, dao.oracle.DAOProveidorOracle, dao.oracle.DAOCompresOracle" %>
<%@ page import="model.Component, model.UnitatMesura, model.Proveidor, model.Compres" %>
<%@ page import="java.util.*" %>

<%
List<UnitatMesura> unitats = new DAOUnitatMesuraOracle().llistarTots();
List<Proveidor> fabricants = new DAOProveidorOracle().llistarTots();
String missatge = "";

if ("POST".equalsIgnoreCase(request.getMethod())) {
    String codiComponent = request.getParameter("codiComponent");
    String nom = request.getParameter("nom");
    String descripcio = request.getParameter("descripcio");
    int stock = Integer.parseInt(request.getParameter("stock"));
    String unitat = request.getParameter("unitat");
    String codiFabricant = request.getParameter("codiFabricant");
    String[] idsProv = request.getParameterValues("prov");
    String[] preusProv = request.getParameterValues("preuProv");

    if (idsProv == null || idsProv.length == 0) {
        missatge = "❌ Cal afegir almenys un proveïdor!";
    } else {
        DAOComponentOracle dao = new DAOComponentOracle();
        DAOCompresOracle daoCompres = new DAOCompresOracle();

        // 1️⃣ Inserir ITEM
        Component item = new Component();
        item.setcodiIntern(codiComponent);
        item.setTipus('C');
        item.setNom(nom);
        item.setDescripcio(descripcio);
        item.setStock(stock);
        boolean itemInserted = dao.inserirItem(item);

        if (itemInserted) {
            // 2️⃣ Inserir COMPONENT
            Component comp = new Component();
            comp.setcodiComponent(codiComponent);
            comp.setcodiFabricant(codiFabricant);
            comp.setunitatMesura(new UnitatMesura(unitat, ""));
            boolean compInserted = dao.inserirComponent(comp);

            if (compInserted) {
                boolean totOK = true;
                // 3️⃣ Inserir COMPRES per cada proveïdor
                for (int i = 0; i < idsProv.length; i++) {
                    Compres compra = new Compres();
                    compra.setComponent(item);
                    Proveidor prov = new Proveidor();
                    prov.setcodiProveidor(idsProv[i]);
                    compra.setProveidor(prov);
                    compra.setpreu(Double.parseDouble(preusProv[i]));
                    if (!daoCompres.inserir(compra)) {
                        totOK = false;
                        break;
                    }
                }
                if (totOK) {
                    missatge = "✅ Component creat correctament amb tots els proveïdors!";
                } else {
                    missatge = "❌ Error inserint alguna compra!";
                }
            } else {
                missatge = "❌ Error inserint el COMPONENT!";
            }
        } else {
            missatge = "❌ Error inserint l'ITEM!";
        }
    }
}
%>

<!DOCTYPE html>
<html lang="ca">
<head>
<meta charset="UTF-8">
<title>Nou Component</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
<script>
function afegirProveidor() {
    let div = document.getElementById("proveidorsDiv");
    let html = `<div class="row g-2 mb-2 border rounded p-2 bg-white">
        <div class="col-md-6">
            <select name="prov" class="form-select" required>
                <option value="">--Selecciona Proveïdor--</option>
                <% for (Proveidor f : fabricants) { %>
                <option value="<%= f.getcodiProveidor() %>"><%= f.getraoSocial() %></option>
                <% } %>
            </select>
        </div>
        <div class="col-md-4">
            <input type="number" step="0.01" name="preuProv" class="form-control" placeholder="Preu" required>
        </div>
        <div class="col-md-2">
            <button type="button" class="btn btn-danger" onclick="this.closest('.row').remove()">🗑️</button>
        </div>
    </div>`;
    div.insertAdjacentHTML("beforeend", html);
}
</script>
</head>
<body class="bg-light">
    <!-- Navbar -->
<nav class="navbar navbar-expand-lg navbar-dark bg-dark">
    <div class="container-fluid">
        <a class="navbar-brand" href="home.jsp">AutoFactory</a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" 
                data-bs-target="#navbarNav" aria-controls="navbarNav" aria-expanded="false" 
                aria-label="Toggle navigation">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="navbarNav">
            <ul class="navbar-nav ms-auto">
                <li class="nav-item"><a class="nav-link active" href="home.jsp">Home</a></li>
                <li class="nav-item"><a class="nav-link" href="components.jsp">Components</a></li>
                <li class="nav-item"><a class="nav-link" href="productes.jsp">Productes</a></li>
                <li class="nav-item">
    <a class="nav-link text-danger" href="logout.jsp">Sortir</a>
</li>

            </ul>
        </div>
    </div>
</nav>

<div class="container mt-4">
    <h1 class="text-center mb-4">➕ Crear Nou Component</h1>
    <% if (!missatge.isEmpty()) { %>
        <div class="alert alert-info text-center"><%= missatge %></div>
    <% } %>

    <!-- FORMULARI CREACIÓ COMPONENT -->
    <form method="post" class="row g-3">
        <div class="col-md-6">
            <label class="form-label">Codi Component</label>
            <input type="text" name="codiComponent" class="form-control" required>
        </div>
        <div class="col-md-6">
            <label class="form-label">Nom</label>
            <input type="text" name="nom" class="form-control" required>
        </div>
        <div class="col-md-6">
            <label class="form-label">Descripció</label>
            <input type="text" name="descripcio" class="form-control">
        </div>
        <div class="col-md-3">
            <label class="form-label">Stock</label>
            <input type="number" name="stock" class="form-control" required>
        </div>
        <div class="col-md-3">
            <label class="form-label">Unitat Mesura</label>
            <select name="unitat" class="form-select" required>
                <option value="">--Selecciona--</option>
                <% for (UnitatMesura u : unitats) { %>
                <option value="<%= u.getCodi() %>"><%= u.getCodi() %> - <%= u.getNom() %></option>
                <% } %>
            </select>
        </div>
        <div class="col-md-6">
            <label class="form-label">Codi Fabricant</label>
            <input type="text" name="codiFabricant" class="form-control" placeholder="Codi fabricant" required>
        </div>

        <!-- PROVEÏDORS -->
        <div class="col-12 mt-4">
            <h4>Proveïdors del Component</h4>
            <div id="proveidorsDiv"></div>
            <button type="button" class="btn btn-primary btn-sm mt-2" onclick="afegirProveidor()">➕ Afegir Proveïdor</button>
        </div>

        <div class="col-12 text-center mt-3">
            <button type="submit" class="btn btn-success">Crear Component</button>
            <a href="components.jsp" class="btn btn-secondary">Cancel·lar</a>
        </div>
    </form>

    <!-- FORMULARI PUJAR FOTO (igual que en editarComponent) -->
    <form method="post" action="${pageContext.request.contextPath}/UploadFotoComponent" enctype="multipart/form-data" class="row g-3 mt-4">
        <input type="hidden" name="codiComponent" value="<%=request.getParameter("codiComponent")%>">
        <div class="col-md-6">
            <label>Foto del component</label>
            <input type="file" name="foto" class="form-control">
            <% 
                String fotoBase64 = request.getAttribute("fotoBase64") != null ? (String)request.getAttribute("fotoBase64") : null;
                if(fotoBase64 != null){ 
            %>
                <img src="data:image/jpeg;base64,<%=fotoBase64%>" class="img-thumbnail mt-2" style="max-width:150px;">
            <% } %>
        </div>
        <div class="col-12 mt-2">
            <button type="submit" class="btn btn-primary">Pujar Foto</button>
        </div>
    </form>
</div>
</body>
</html>