<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, java.sql.*, java.util.Base64" %>
<%@ page import="dao.oracle.DAOComponentOracle" %>
<%@ page import="model.Component" %>

<%@ page session="true" %>

<%
    if (session.getAttribute("usuariSessio") == null) {
        response.sendRedirect("index.jsp");
        return;
    }
%>
<%
    String missatge = null;
    String tipusMissatge = "success";

    // ---------- ELIMINAR COMPONENT ----------
    String eliminarCodi = request.getParameter("eliminar");
    if (eliminarCodi != null && !eliminarCodi.isEmpty()) {
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DriverManager.getConnection(
                "jdbc:oracle:thin:@10.2.140.182:1521/XEPDB1","alumne","alumne"
            );
            ps = conn.prepareStatement("DELETE FROM COMPRES WHERE CODI_COMPONENT=?");
            ps.setString(1, eliminarCodi);
            ps.executeUpdate();
            ps.close();

            ps = conn.prepareStatement("DELETE FROM COMPONENT WHERE CODI_COMPONENT=?");
            ps.setString(1, eliminarCodi);
            ps.executeUpdate();
            ps.close();

            ps = conn.prepareStatement("DELETE FROM ITEM WHERE CODI_ITEM=?");
            ps.setString(1, eliminarCodi);
            ps.executeUpdate();
            ps.close();

            missatge = "Component " + eliminarCodi + " eliminat correctament!";
        } catch (Exception e) {
            e.printStackTrace();
            missatge = "Error eliminant component";
            tipusMissatge = "danger";
        } finally {
            if (ps != null) try { ps.close(); } catch(Exception ex){}
            if (conn != null) try { conn.close(); } catch(Exception ex){}
        }
    }

    // ---------- CARREGAR COMPONENTS ----------
    DAOComponentOracle daoComp = new DAOComponentOracle();
    List<Component> components = daoComp.llistarTots();

    // ---------- FOTOS ----------
    Map<String, String> fotosMap = new HashMap<>();
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    try {
        conn = DriverManager.getConnection(
            "jdbc:oracle:thin:@10.2.140.182:1521/XEPDB1","alumne","alumne");
        ps = conn.prepareStatement("SELECT CODI_ITEM, FOTO FROM ITEM WHERE FOTO IS NOT NULL");
        rs = ps.executeQuery();
        while (rs.next()) {
            Blob blob = rs.getBlob("FOTO");
            fotosMap.put(
                rs.getString("CODI_ITEM"),
                Base64.getEncoder().encodeToString(blob.getBytes(1,(int)blob.length()))
            );
        }
    } catch(Exception e){ e.printStackTrace(); }
    finally{
        if(rs!=null) try{rs.close();}catch(Exception e){}
        if(ps!=null) try{ps.close();}catch(Exception e){}
        if(conn!=null) try{conn.close();}catch(Exception e){}
    }

    // ---------- BUSCADOR ----------
    String buscar = request.getParameter("buscar");
    List<Component> filtrats = new ArrayList<>();
    for(Component c : components){
        if(buscar==null || buscar.isEmpty() ||
           c.getcodiComponent().toLowerCase().contains(buscar.toLowerCase()) ||
           c.getNom().toLowerCase().contains(buscar.toLowerCase())){
            filtrats.add(c);
        }
    }

    // ---------- PAGINACIÓ ----------
    int pagina = 1, perPagina = 5;
    if(request.getParameter("pagina")!=null)
        pagina = Integer.parseInt(request.getParameter("pagina"));
    int totalPagines = (int)Math.ceil((double)filtrats.size()/perPagina);
    int inici = (pagina-1)*perPagina;
    int fi = Math.min(inici+perPagina, filtrats.size());
    List<Component> componentsPagina = filtrats.subList(inici, fi);
%>

<!DOCTYPE html>
<html lang="ca">
<head>
<meta charset="UTF-8">
<title>Components</title>
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.1/font/bootstrap-icons.css">
</head>

<body class="bg-light">

<!-- NAVBAR -->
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
                <li class="nav-item"><a class="nav-link active" href="components.jsp">Components</a></li>
                <li class="nav-item"><a class="nav-link" href="productes.jsp">Productes</a></li>
                <li class="nav-item">
    <a class="nav-link text-danger" href="logout.jsp">Sortir</a>
</li>

            </ul>
        </div>
    </div>
</nav>

<div class="container mt-4">

    <% if(missatge!=null){ %>
        <div class="alert alert-<%=tipusMissatge%> text-center"><%=missatge%></div>
    <% } %>

    <h1 class="text-center mb-4">Llista de Components</h1>

    <div class="d-flex justify-content-between align-items-center mb-3">
        <a href="nouComponent.jsp" class="btn btn-success">
            <i class="bi bi-plus-circle"></i> Nou Component
        </a>

        <!-- BUSCADOR (mateix estil que productes) -->
        <form method="get" class="d-flex">
            <input type="text" name="buscar" class="form-control me-2"
                   placeholder="Buscar per codi o nom"
                   value="<%=buscar!=null?buscar:""%>">
            <button class="btn btn-primary">
                <i class="bi bi-search"></i>
            </button>
        </form>
    </div>

    <table class="table table-bordered table-striped">
        <thead class="table-dark">
            <tr>
                <th>Foto</th>
                <th>Codi</th>
                <th>Nom</th>
                <th>Stock</th>
                <th>Preu Mig</th>
                <th>Unitat</th>
                <th>Accions</th>
            </tr>
        </thead>
        <tbody>
        <% for(Component c : componentsPagina){
            String foto = fotosMap.get(c.getcodiComponent()); %>
            <tr>
                <td class="text-center">
                    <% if(foto!=null){ %>
                        <img src="data:image/jpeg;base64,<%=foto%>" class="img-thumbnail" style="width:50px;height:50px;">
                    <% } else { %>—<% } %>
                </td>
                <td><%=c.getcodiComponent()%></td>
                <td><%=c.getNom()%></td>
                <td><%=c.getStock()%></td>
                <td><%=c.getpreuMig()%></td>
                <td><%=c.getunitatMesura()!=null?c.getunitatMesura().getCodi():""%></td>
                <td>
                    <a href="editarComponent.jsp?codi=<%=c.getcodiComponent()%>"
                       class="btn btn-primary btn-sm">
                        <i class="bi bi-pencil"></i>
                    </a>
                    <a href="components.jsp?eliminar=<%=c.getcodiComponent()%>"
                       class="btn btn-danger btn-sm"
                       onclick="return confirm('Eliminar component?');">
                        <i class="bi bi-trash"></i>
                    </a>
                </td>
            </tr>
        <% } %>
        </tbody>
    </table>

    <!-- PAGINACIÓ -->
    <nav>
        <ul class="pagination justify-content-center">
            <% for(int i=1;i<=totalPagines;i++){ %>
                <li class="page-item <%=i==pagina?"active":""%>">
                    <a class="page-link"
                       href="components.jsp?buscar=<%=buscar!=null?buscar:""%>&pagina=<%=i%>">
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