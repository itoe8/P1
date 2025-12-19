<%@page import="java.sql.*"%>
<%@page import="java.util.*"%>
<%@page import="java.util.Base64"%>
<%@page import="dao.oracle.DAOProducteOracle"%>
<%@page import="model.Producte"%>

<%@ page session="true" %>

<%
    if (session.getAttribute("usuariSessio") == null) {
        response.sendRedirect("index.jsp");
        return;
    }
%>
<%
    String missatge = "";

    // ---------------- ELIMINAR PRODUCTE ----------------
    String eliminarCodi = request.getParameter("eliminar");
    if(eliminarCodi != null && !eliminarCodi.isEmpty()){
        Connection conn = null;
        PreparedStatement ps = null;
        try{
            conn = DriverManager.getConnection(
                "jdbc:oracle:thin:@10.2.140.182:1521/XEPDB1","alumne","alumne");

            // 1?? FORMACIO_PRODUCTE
            ps = conn.prepareStatement(
                "DELETE FROM FORMACIO_PRODUCTE WHERE CODI_PRODUCTE=? OR CODI_ITEM=?");
            ps.setString(1, eliminarCodi);
            ps.setString(2, eliminarCodi);
            ps.executeUpdate();
            ps.close();

            // 2?? PRODUCTE
            ps = conn.prepareStatement("DELETE FROM PRODUCTE WHERE CODI_PRODUCTE=?");
            ps.setString(1, eliminarCodi);
            ps.executeUpdate();
            ps.close();

            // 3?? ITEM
            ps = conn.prepareStatement("DELETE FROM ITEM WHERE CODI_ITEM=?");
            ps.setString(1, eliminarCodi);
            ps.executeUpdate();
            ps.close();

            missatge = "? Producte " + eliminarCodi + " eliminat correctament!";
        }catch(Exception e){
            e.printStackTrace();
            missatge = "? Error en eliminar el producte " + eliminarCodi;
        }finally{
            if(ps!=null) try{ps.close();}catch(Exception ex){}
            if(conn!=null) try{conn.close();}catch(Exception ex){}
        }
    }

    // ---------------- CARREGAR PRODUCTES ----------------
    DAOProducteOracle daoProd = new DAOProducteOracle();
    List<Producte> productes = daoProd.llistarTots();

    // ---------------- FOTOS ----------------
    Map<String, String> fotosMap = new HashMap<>();
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    try {
        conn = DriverManager.getConnection(
            "jdbc:oracle:thin:@10.2.140.182:1521/XEPDB1","alumne","alumne");
        ps = conn.prepareStatement("SELECT CODI_ITEM, FOTO FROM ITEM WHERE FOTO IS NOT NULL");
        rs = ps.executeQuery();
        while(rs.next()){
            Blob blob = rs.getBlob("FOTO");
            if(blob != null){
                fotosMap.put(
                    rs.getString("CODI_ITEM"),
                    Base64.getEncoder().encodeToString(blob.getBytes(1,(int)blob.length()))
                );
            }
        }
    }catch(Exception e){ e.printStackTrace(); }
    finally{
        if(rs!=null) try{rs.close();}catch(Exception e){}
        if(ps!=null) try{ps.close();}catch(Exception e){}
        if(conn!=null) try{conn.close();}catch(Exception e){}
    }

    // ---------------- BUSCADOR ----------------
    String buscar = request.getParameter("buscar");
    List<Producte> productesFiltrats = new ArrayList<>();
    for(Producte p : productes){
        if(buscar == null || buscar.isEmpty()
            || p.getCodiProducte().toLowerCase().contains(buscar.toLowerCase())
            || p.getNom().toLowerCase().contains(buscar.toLowerCase())){
            productesFiltrats.add(p);
        }
    }

    // ---------------- PAGINACIÓ ----------------
    int pagina = 1;
    int perPagina = 5;
    String paginaParam = request.getParameter("pagina");
    if(paginaParam != null){
        try{ pagina = Integer.parseInt(paginaParam); }catch(Exception e){}
    }

    int totalItems = productesFiltrats.size();
    int totalPagines = (int)Math.ceil((double)totalItems / perPagina);
    int inici = (pagina - 1) * perPagina;
    int fi = Math.min(inici + perPagina, totalItems);

    List<Producte> productesPagina = productesFiltrats.subList(inici, fi);
%>

<!DOCTYPE html>
<html lang="ca">
<head>
<meta charset="UTF-8">
<title>Productes</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
</head>
<body class="bg-light">

<!-- Navbar -->
<nav class="navbar navbar-expand-lg navbar-dark bg-dark">
    <div class="container-fluid">
        <a class="navbar-brand" href="home.jsp">AutoFactory</a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse"
                data-bs-target="#navbarNav">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="navbarNav">
            <ul class="navbar-nav ms-auto">
                <li class="nav-item"><a class="nav-link" href="home.jsp">Home</a></li>
                <li class="nav-item"><a class="nav-link" href="components.jsp">Components</a></li>
                <li class="nav-item"><a class="nav-link active" href="productes.jsp">Productes</a></li>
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

    <h1 class="text-center mb-4">Llista de Productes</h1>

    <div class="d-flex justify-content-between mb-3">
        <a href="nouProducte.jsp" class="btn btn-success">
            <i class="bi bi-plus-circle"></i> Nou Producte
        </a>

        <!-- Buscador -->
        <form method="get" class="d-flex">
            <input type="text" name="buscar" class="form-control me-2"
                   placeholder="Buscar per codi o nom"
                   value="<%= buscar!=null?buscar:"" %>">
            <button class="btn btn-primary"><i class="bi bi-search"></i></button>
        </form>
    </div>

    <table class="table table-bordered table-striped">
        <thead class="table-dark">
            <tr>
                <th>Foto</th>
                <th>Codi</th>
                <th>Nom</th>
                <th>Descripció</th>
                <th>Stock</th>
               
                <th>Accions</th>
            </tr>
        </thead>
        <tbody>
        <% if(!productesPagina.isEmpty()){
            for(Producte p : productesPagina){
                String foto = fotosMap.get(p.getCodiProducte());
        %>
            <tr>
                <td class="text-center">
                    <% if(foto!=null){ %>
                        <img src="data:image/jpeg;base64,<%=foto%>"
                             class="img-thumbnail" style="width:50px;height:50px;">
                    <% } else { %>?<% } %>
                </td>
                <td><%=p.getCodiProducte()%></td>
                <td><%=p.getNom()%></td>
                <td><%=p.getDescripcio()%></td>
                <td><%=p.getStock()%></td>
            
                <td>
                    <a href="editarProducte.jsp?codi=<%=p.getCodiProducte()%>"
                       class="btn btn-primary btn-sm">
                        <i class="bi bi-pencil"></i>
                    </a>
                    <a href="productes.jsp?eliminar=<%=p.getCodiProducte()%>"
                       onclick="return confirm('Segur que vols eliminar aquest producte?');"
                       class="btn btn-danger btn-sm">
                        <i class="bi bi-trash"></i>
                    </a>
                           <a href="informeProductes?codiProducte=<%=p.getCodiProducte()%>"
   class="btn btn-secondary btn-sm"
   title="Descarregar Informe">
    <i class="bi bi-file-earmark-pdf"></i>
</a>
                       
                </td>
            </tr>
        <% } } else { %>
            <tr>
                <td colspan="7" class="text-center">No hi ha productes</td>
            </tr>
        <% } %>
        </tbody>
    </table>

    <!-- PAGINACIÓ -->
    <nav>
        <ul class="pagination justify-content-center">
            <% for(int i=1;i<=totalPagines;i++){ %>
                <li class="page-item <%= i==pagina?"active":"" %>">
                    <a class="page-link"
                       href="productes.jsp?buscar=<%=buscar!=null?buscar:""%>&pagina=<%=i%>">
                        <%=i%>
                    </a>
                </li>
            <% } %>
        </ul>
    </nav>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>