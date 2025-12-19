<%@page contentType="text/html;charset=UTF-8" language="java" %>
<%@page import="java.sql.*, java.util.*, java.io.InputStream, java.util.Base64" %>
<%@page import="model.Component, model.Proveidor"%>
<%
    String missatge = "";
    String codi = request.getParameter("codiComponent");
    if(codi == null) codi = request.getParameter("codi");

    // --------- PROCESSAR MODIFICACIÓ DEL COMPONENT ---------
    if ("POST".equalsIgnoreCase(request.getMethod()) && request.getParameter("nom") != null) {
        String nom = request.getParameter("nom");
        String descripcio = request.getParameter("descripcio");
        int stock = Integer.parseInt(request.getParameter("stock"));
        
        String[] proveidorsForm = request.getParameterValues("proveidor");
        String[] preusForm = request.getParameterValues("preu");
        
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DriverManager.getConnection(
                "jdbc:oracle:thin:@10.2.140.182:1521/XEPDB1",
                "alumne",
                "alumne"
            );
            // Actualitzar el component
            ps = conn.prepareStatement("UPDATE ITEM SET IT_NOM=?, IT_DESC=?, IT_STOCK=? WHERE CODI_ITEM=?");
            ps.setString(1, nom);
            ps.setString(2, descripcio);
            ps.setInt(3, stock);
            ps.setString(4, codi);
            ps.executeUpdate();
            ps.close();
            
            // Actualitzar proveïdors: esborra els antics i insereix els nous
            ps = conn.prepareStatement("DELETE FROM COMPRES WHERE CODI_COMPONENT=?");
            ps.setString(1, codi);
            ps.executeUpdate();
            ps.close();
            
            if (proveidorsForm != null) {
                for (int i = 0; i < proveidorsForm.length; i++) {
                    ps = conn.prepareStatement("INSERT INTO COMPRES (CODI_COMPONENT, CODI_PROVEIDOR, PREU) VALUES (?, ?, ?)");
                    ps.setString(1, codi);
                    ps.setString(2, proveidorsForm[i]);
                    ps.setDouble(3, Double.parseDouble(preusForm[i]));
                    ps.executeUpdate();
                    ps.close();
                }
            }
            missatge = "Component actualitzat correctament!";
        } catch (Exception e) {
            e.printStackTrace();
            missatge = "Error actualitzant component: " + e.getMessage();
        } finally {
            if(ps != null) try{ ps.close(); } catch(Exception ex){}
            if(conn != null) try{ conn.close(); } catch(Exception ex){}
        }
    }

    // --------- CARREGAR DADES DEL COMPONENT ---------
    if(codi == null || codi.isEmpty()){
        out.println("<p style='color:red;'>Component no indicat!</p>");
        return;
    }
    
    Component c = null;
    List<String> proveidors = new ArrayList<>();
    List<Double> preus = new ArrayList<>();
    List<Proveidor> totsProveidors = new ArrayList<>();
    String fotoBase64 = null;
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    try {
        conn = DriverManager.getConnection(
            "jdbc:oracle:thin:@10.2.140.182:1521/XEPDB1",
            "alumne",
            "alumne"
        );

        // Carregar tots els proveïdors
        ps = conn.prepareStatement("SELECT CODI_PROVEIDOR, RAO_SOCIAL FROM PROVEIDOR ORDER BY CODI_PROVEIDOR");
        rs = ps.executeQuery();
        while(rs.next()){
            Proveidor p = new Proveidor();
            p.setcodiProveidor(rs.getString("CODI_PROVEIDOR"));
            p.setraoSocial(rs.getString("RAO_SOCIAL"));
            totsProveidors.add(p);
        }
        rs.close(); ps.close();

        // Carregar component
        ps = conn.prepareStatement(
            "SELECT i.CODI_ITEM, i.IT_NOM, i.IT_DESC, i.IT_STOCK, i.FOTO " +
            "FROM ITEM i JOIN COMPONENT c ON i.CODI_ITEM = c.CODI_COMPONENT " +
            "WHERE i.CODI_ITEM=?"
        );
        ps.setString(1, codi);
        rs = ps.executeQuery();
        if(rs.next()){
            c = new Component();
            c.setcodiComponent(rs.getString("CODI_ITEM"));
            c.setNom(rs.getString("IT_NOM"));
            c.setDescripcio(rs.getString("IT_DESC"));
            c.setStock(rs.getInt("IT_STOCK"));
            // Foto a Base64
            Blob blob = rs.getBlob("FOTO");
            if(blob != null){
                byte[] bytes = blob.getBytes(1, (int) blob.length());
                fotoBase64 = Base64.getEncoder().encodeToString(bytes);
            }
        } else {
            out.println("<p style='color:red;'>Component no trobat!</p>");
            return;
        }
        rs.close(); ps.close();

        // Carregar proveïdors del component
        ps = conn.prepareStatement("SELECT CODI_PROVEIDOR, PREU FROM COMPRES WHERE CODI_COMPONENT=?");
        ps.setString(1, codi);
        rs = ps.executeQuery();
        while(rs.next()){
            proveidors.add(rs.getString("CODI_PROVEIDOR"));
            preus.add(rs.getDouble("PREU"));
        }
        rs.close(); ps.close();
    } catch(Exception e){
        e.printStackTrace();
        out.println("<p style='color:red;'>ERROR: "+e.getMessage()+"</p>");
    } finally {
        if(rs!=null) try{rs.close();}catch(Exception ex){}
        if(ps!=null) try{ps.close();}catch(Exception ex){}
        if(conn!=null) try{conn.close();}catch(Exception ex){}
    }
%>

<!DOCTYPE html>
<html lang="ca">
<head>
<meta charset="UTF-8">
<title>Editar Component</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
<script>
function afegirProveidor(){
    let div = document.getElementById("proveidorsDiv");
    let html = `
    <div class="row g-2 mb-2">
        <div class="col-md-6">
            <select name="proveidor" class="form-select" required>
                <option value="">--Selecciona Proveïdor--</option>
                <% for(Proveidor p : totsProveidors){ %>
                <option value="<%=p.getcodiProveidor()%>"><%=p.getraoSocial()%></option>
                <% } %>
            </select>
        </div>
        <div class="col-md-4">
            <input type="number" step="0.01" name="preu" class="form-control" placeholder="Preu" required>
        </div>
        <div class="col-md-2">
            <button type="button" class="btn btn-danger" onclick="this.parentElement.parentElement.remove()">Eliminar</button>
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
    <% if(!missatge.isEmpty()){ %>
        <div class="alert alert-success text-center"><%=missatge%></div>
    <% } %>
    <h2 class="text-center mb-4">Editar Component <%=c.getcodiComponent()%></h2>
    
    <!-- FORMULARI PRINCIPAL: nom, descripció, stock i proveïdors -->
    <form method="post" class="row g-3">
        <input type="hidden" name="codiComponent" value="<%=c.getcodiComponent()%>">
        <div class="col-md-6">
            <label>Nom</label>
            <input type="text" name="nom" class="form-control" value="<%=c.getNom()%>" required>
        </div>
        <div class="col-md-6">
            <label>Descripció</label>
            <input type="text" name="descripcio" class="form-control" value="<%=c.getDescripcio()%>">
        </div>
        <div class="col-md-3">
            <label>Stock</label>
            <input type="number" name="stock" class="form-control" value="<%=c.getStock()%>" required>
        </div>
        <!-- PROVEÏDORS -->
        <div class="col-12 mt-4">
            <h5>Proveïdors del component</h5>
            <div id="proveidorsDiv">
                <% for(int i=0;i<proveidors.size();i++){ %>
                <div class="row g-2 mb-2">
                    <div class="col-md-6">
                        <select name="proveidor" class="form-select" required>
                            <option value="">--Selecciona Proveïdor--</option>
                            <% for(Proveidor p : totsProveidors){ %>
                            <option value="<%=p.getcodiProveidor()%>" <%= p.getcodiProveidor().equals(proveidors.get(i)) ? "selected" : "" %>>
                                <%= p.getraoSocial() %>
                            </option>
                            <% } %>
                        </select>
                    </div>
                    <div class="col-md-4">
                        <input type="number" step="0.01" name="preu" class="form-control" value="<%=preus.get(i)%>">
                    </div>
                    <div class="col-md-2">
                        <button type="button" class="btn btn-danger" onclick="this.parentElement.parentElement.remove()">Eliminar</button>
                    </div>
                </div>
                <% } %>
            </div>
            <button type="button" class="btn btn-primary btn-sm mt-2" onclick="afegirProveidor()">Afegir proveïdor</button>
        </div>
        <div class="col-12 text-center mt-4">
            <button type="submit" class="btn btn-success">Actualitzar Component</button>
            <a href="components.jsp" class="btn btn-secondary">Cancel·lar / Tornar</a>
        </div>
    </form>
    
    <!-- FORMULARI EXCLUSIU PER PUJAR FOTO -->
    <form method="post" action="${pageContext.request.contextPath}/UploadFotoComponent" enctype="multipart/form-data" class="row g-3 mt-4">
        <input type="hidden" name="codiComponent" value="<%=c.getcodiComponent()%>">
        <div class="col-md-6">
            <label>Foto del component</label>
            <input type="file" name="foto" class="form-control">
            <% if(fotoBase64 != null){ %>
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