<%@page contentType="text/html;charset=UTF-8" language="java"%>
<%@page import="java.sql.*, java.util.*, java.util.Base64"%>
<%@page import="model.Producte, model.Component, model.Item, model.FormacioProducte"%>

<%
    String missatge = "";
    String codi = request.getParameter("codiProducte");
    if(codi == null) codi = request.getParameter("codi");

    if(codi == null || codi.isEmpty()){
        out.println("Producte no indicat!");
        return;
    }

    Producte p = null;
    List<FormacioProducte> formacioActual = new ArrayList<>();
    List<Component> components = new ArrayList<>();
    List<Producte> subproductes = new ArrayList<>();
    String fotoBase64 = null;

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try{
        conn = DriverManager.getConnection(
            "jdbc:oracle:thin:@10.2.140.182:1521/XEPDB1",
            "alumne",
            "alumne"
        );

        /* ================= ACTUALITZAR PRODUCTE ================= */
        if("POST".equalsIgnoreCase(request.getMethod()) && request.getParameter("nom") != null){
            String nom = request.getParameter("nom");
            String descripcio = request.getParameter("descripcio");
            int stock = Integer.parseInt(request.getParameter("stock"));

            ps = conn.prepareStatement(
                "UPDATE ITEM SET IT_NOM=?, IT_DESC=?, IT_STOCK=? WHERE CODI_ITEM=?"
            );
            ps.setString(1, nom);
            ps.setString(2, descripcio);
            ps.setInt(3, stock);
            ps.setString(4, codi);
            ps.executeUpdate();
            ps.close();

            ps = conn.prepareStatement(
                "DELETE FROM FORMACIO_PRODUCTE WHERE CODI_PRODUCTE=?"
            );
            ps.setString(1, codi);
            ps.executeUpdate();
            ps.close();

            String[] comps = request.getParameterValues("component");
            String[] compQuant = request.getParameterValues("compQuant");
            if(comps != null){
                ps = conn.prepareStatement(
                    "INSERT INTO FORMACIO_PRODUCTE (CODI_ITEM, CODI_PRODUCTE, QUANTITAT) VALUES (?,?,?)"
                );
                for(int i=0;i<comps.length;i++){
                    ps.setString(1, comps[i]);
                    ps.setString(2, codi);
                    ps.setDouble(3, Double.parseDouble(compQuant[i]));
                    ps.executeUpdate();
                }
                ps.close();
            }

            String[] subs = request.getParameterValues("subproducte");
            String[] subQuant = request.getParameterValues("subQuant");
            if(subs != null){
                ps = conn.prepareStatement(
                    "INSERT INTO FORMACIO_PRODUCTE (CODI_ITEM, CODI_PRODUCTE, QUANTITAT) VALUES (?,?,?)"
                );
                for(int i=0;i<subs.length;i++){
                    ps.setString(1, subs[i]);
                    ps.setString(2, codi);
                    ps.setDouble(3, Double.parseDouble(subQuant[i]));
                    ps.executeUpdate();
                }
                ps.close();
            }

            missatge = "Producte actualitzat correctament!";
        }

        /* ================= CARREGAR PRODUCTE ================= */
        ps = conn.prepareStatement(
            "SELECT CODI_ITEM, IT_NOM, IT_DESC, IT_STOCK, FOTO FROM ITEM WHERE CODI_ITEM=?"
        );
        ps.setString(1, codi);
        rs = ps.executeQuery();

        if(rs.next()){
            p = new Producte();
            p.setCodiProducte(rs.getString("CODI_ITEM"));
            p.setNom(rs.getString("IT_NOM"));
            p.setDescripcio(rs.getString("IT_DESC"));
            p.setStock(rs.getInt("IT_STOCK"));

            Blob foto = rs.getBlob("FOTO");
            if(foto != null){
                byte[] bytes = foto.getBytes(1, (int)foto.length());
                fotoBase64 = Base64.getEncoder().encodeToString(bytes);
            }
        }
        rs.close(); ps.close();

        /* ================= COMPONENTS DISPONIBLES ================= */
        ps = conn.prepareStatement(
            "SELECT c.CODI_COMPONENT, i.CODI_ITEM, i.IT_NOM FROM COMPONENT c JOIN ITEM i ON c.CODI_COMPONENT=i.CODI_ITEM"
        );
        rs = ps.executeQuery();
        while(rs.next()){
            Component cObj = new Component();
            cObj.setcodiComponent(rs.getString("CODI_COMPONENT"));
            cObj.setNom(rs.getString("IT_NOM"));
            components.add(cObj);
        }
        rs.close(); ps.close();

        /* ================= SUBPRODUCTES DISPONIBLES ================= */
        ps = conn.prepareStatement(
            "SELECT p.CODI_PRODUCTE, i.IT_NOM FROM PRODUCTE p JOIN ITEM i ON p.CODI_PRODUCTE=i.CODI_ITEM"
        );
        rs = ps.executeQuery();
        while(rs.next()){
            if(!rs.getString("CODI_PRODUCTE").equals(codi)){
                Producte sp = new Producte();
                sp.setCodiProducte(rs.getString("CODI_PRODUCTE"));
                sp.setNom(rs.getString("IT_NOM"));
                subproductes.add(sp);
            }
        }
        rs.close(); ps.close();

        /* ================= FORMACIÓ ACTUAL ================= */
        ps = conn.prepareStatement(
            "SELECT fp.CODI_ITEM, fp.QUANTITAT, i.IT_NOM, i.TIPUS FROM FORMACIO_PRODUCTE fp JOIN ITEM i ON fp.CODI_ITEM=i.CODI_ITEM WHERE fp.CODI_PRODUCTE=?"
        );
        ps.setString(1, codi);
        rs = ps.executeQuery();
        while(rs.next()){
            FormacioProducte f = new FormacioProducte();
            Item it = new Item();
            it.setcodiIntern(rs.getString("CODI_ITEM"));
            it.setNom(rs.getString("IT_NOM"));
            it.setTipus(rs.getString("TIPUS").charAt(0));
            f.setitem(it);
            f.setquantitat(rs.getDouble("QUANTITAT"));
            formacioActual.add(f);
        }
        rs.close(); ps.close();

    } catch(Exception e){
        e.printStackTrace();
    } finally {
        if(conn!=null) conn.close();
    }
%>

<!DOCTYPE html>
<html lang="ca">
<head>
<meta charset="UTF-8">
<title>Editar Producte</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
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

<% if(!missatge.isEmpty()){ %>
<div class="alert alert-success text-center"><%=missatge%></div>
<% } %>

<h2 class="text-center mb-4">Editar Producte <%=p.getCodiProducte()%></h2>

<!-- FORMULARI PRINCIPAL -->
<form method="post" class="row g-3">
    <input type="hidden" name="codiProducte" value="<%=p.getCodiProducte()%>">

    <!-- Nom i Descripció -->
    <div class="col-md-6">
        <label>Nom</label>
        <input type="text" name="nom" class="form-control" value="<%=p.getNom()%>" required>
    </div>
    <div class="col-md-6">
        <label>Descripció</label>
        <input type="text" name="descripcio" class="form-control" value="<%=p.getDescripcio()%>">
    </div>

    <!-- Stock -->
    <div class="col-md-3">
        <label>Stock</label>
        <input type="number" name="stock" class="form-control" value="<%=p.getStock()%>" required>
    </div>

    <!-- Components -->
    <div class="col-12 mt-3">
        <h5>Components</h5>
        <div id="componentsDiv">
            <% for(FormacioProducte f : formacioActual){ 
                   if(f.getitem().getTipus()=='C'){ %>
            <div class="row g-2 mb-2">
                <div class="col-md-6">
                    <input type="text" class="form-control" value="<%=f.getitem().getNom()%>" readonly>
                    <input type="hidden" name="component" value="<%=f.getitem().getcodiIntern()%>">
                </div>
                <div class="col-md-4">
                    <input type="number" step="0.01" name="compQuant" class="form-control" value="<%=f.getquantitat()%>" required>
                </div>
                <div class="col-md-2">
                    <button type="button" class="btn btn-danger" onclick="this.parentElement.parentElement.remove()">Eliminar?</button>
                </div>
            </div>
            <% } } %>
        </div>
        <button type="button" class="btn btn-primary btn-sm mt-2" onclick="afegirComponent()">Afegir Component</button>
    </div>

    <!-- Subproductes -->
    <div class="col-12 mt-3">
        <h5>Subproductes</h5>
        <div id="subproductsDiv">
            <% for(FormacioProducte f : formacioActual){ 
                   if(f.getitem().getTipus()=='P'){ %>
            <div class="row g-2 mb-2">
                <div class="col-md-6">
                    <input type="text" class="form-control" value="<%=f.getitem().getNom()%>" readonly>
                    <input type="hidden" name="subproducte" value="<%=f.getitem().getcodiIntern()%>">
                </div>
                <div class="col-md-4">
                    <input type="number" step="0.01" name="subQuant" class="form-control" value="<%=f.getquantitat()%>" required>
                </div>
                <div class="col-md-2">
                    <button type="button" class="btn btn-danger" onclick="this.parentElement.parentElement.remove()">Eliminar?</button>
                </div>
            </div>
            <% } } %>
        </div>
        <button type="button" class="btn btn-primary btn-sm mt-2" onclick="afegirSubproducte()">Afegir Subproducte</button>
    </div>

    <!-- Botons -->
    <div class="col-12 text-center mt-3">
        <button type="submit" class="btn btn-success">Actualitzar Producte</button>
        <a href="productes.jsp" class="btn btn-secondary">Cancel·lar/Tornar Enrere</a>
    </div>
</form>

<!-- ================= FOTO ================= -->
<hr class="my-4">

<form method="post"
      action="${pageContext.request.contextPath}/UploadFotoProducte"
      enctype="multipart/form-data">

<input type="hidden" name="codiProducte" value="<%=p.getCodiProducte()%>">

<label>Foto del producte</label>
<input type="file" name="foto" class="form-control">

<% if(fotoBase64 != null){ %>
<img src="data:image/jpeg;base64,<%=fotoBase64%>"
     class="img-thumbnail mt-2"
     style="max-width:200px;">
<% } %>

<button type="submit" class="btn btn-primary mt-2">Pujar foto</button>
</form>

</div>
</body>
</html>