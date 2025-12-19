<%@page import="dao.oracle.DAOItemOracle, dao.oracle.DAOProducteOracle, dao.oracle.DAOFormacioProducteOracle, dao.oracle.DAOComponentOracle"%>
<%@page import="model.Producte, model.Component, model.Item, model.FormacioProducte, model.UnitatMesura"%>
<%@page import="java.util.*, java.sql.*"%>
<%
    // -------- Carregar unitats, components i subproductes --------
    List<UnitatMesura> unitats = new ArrayList<>();
    List<Component> components = new ArrayList<>();
    List<Producte> subproductes = new ArrayList<>();
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    try {
        conn = DriverManager.getConnection("jdbc:oracle:thin:@10.2.140.182:1521/XEPDB1","alumne","alumne");

        // Unitats
        ps = conn.prepareStatement("SELECT CODI, NOM FROM UNITAT_MESURA ORDER BY CODI");
        rs = ps.executeQuery();
        while (rs.next()) unitats.add(new UnitatMesura(rs.getString("CODI"), rs.getString("NOM")));
        rs.close(); ps.close();

        // Components
        ps = conn.prepareStatement(
            "SELECT c.CODI_COMPONENT, i.CODI_ITEM, i.IT_NOM " +
            "FROM COMPONENT c JOIN ITEM i ON c.CODI_COMPONENT = i.CODI_ITEM ORDER BY i.IT_NOM"
        );
        rs = ps.executeQuery();
        while (rs.next()) {
            Component c = new Component();
            c.setcodiComponent(rs.getString("CODI_COMPONENT"));
            c.setcodiIntern(rs.getString("CODI_ITEM"));
            c.setNom(rs.getString("IT_NOM"));
            components.add(c);
        }
        rs.close(); ps.close();

        // Subproductes
        ps = conn.prepareStatement(
            "SELECT p.CODI_PRODUCTE, i.CODI_ITEM, i.IT_NOM " +
            "FROM PRODUCTE p JOIN ITEM i ON p.CODI_PRODUCTE = i.CODI_ITEM ORDER BY i.IT_NOM"
        );
        rs = ps.executeQuery();
        while (rs.next()) {
            Producte pr = new Producte();
            pr.setCodiProducte(rs.getString("CODI_PRODUCTE"));
            pr.setcodiIntern(rs.getString("CODI_ITEM"));
            pr.setNom(rs.getString("IT_NOM"));
            subproductes.add(pr);
        }
        rs.close(); ps.close();

    } catch (Exception e) { e.printStackTrace();
    } finally { if(rs!=null) try{rs.close();}catch(Exception ex){} if(ps!=null) try{ps.close();}catch(Exception ex){} if(conn!=null) try{conn.close();}catch(Exception ex){} }

    String missatge = "";
    String nouCodiProducte = "";
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String codiProducte = request.getParameter("codiProducte");
        String nom = request.getParameter("nom");
        String descripcio = request.getParameter("descripcio");
        int stock = 0;
        try { stock = Integer.parseInt(request.getParameter("stock")); } catch(Exception e){ missatge="? Stock invàlid!"; }

        if (missatge.isEmpty()) {
            Producte p = new Producte();
            p.setCodiProducte(codiProducte);
            p.setcodiIntern(codiProducte);
            p.setNom(nom);
            p.setDescripcio(descripcio);
            p.setStock(stock);
            p.setTipus('P');
            DAOProducteOracle daoP = new DAOProducteOracle();
            boolean ok = daoP.inserir(p);
            if (ok) {
                missatge = "? Producte creat correctament!";
                nouCodiProducte = codiProducte;

                // -------------------- Components --------------------
                String[] comps = request.getParameterValues("component");
                String[] compQuant = request.getParameterValues("compQuant");
                if (comps != null) {
                    DAOItemOracle daoI = new DAOItemOracle();
                    DAOFormacioProducteOracle daoF = new DAOFormacioProducteOracle();
                    for (int i=0; i<comps.length; i++) {
                        String codiComp = comps[i];
                        double quant = Double.parseDouble(compQuant[i]);
                        Component cObj = null;
                        for(Component c1 : components) if(c1.getcodiComponent().equals(codiComp)){cObj=c1; break;}
                        if(cObj!=null){
                            Item itemComp = daoI.obtenirPerCodi(cObj.getcodiIntern());
                            if(itemComp==null){
                                itemComp = new Item();
                                itemComp.setcodiIntern(cObj.getcodiIntern());
                                itemComp.setTipus('C');
                                itemComp.setNom(cObj.getNom());
                                itemComp.setStock(0);
                                daoI.inserir(itemComp);
                            }
                            FormacioProducte f = new FormacioProducte();
                            f.setProducte(p);
                            f.setitem(itemComp);
                            f.setquantitat(quant);
                            daoF.inserir(f);
                        }
                    }
                }

                // -------------------- Subproductes --------------------
                String[] subs = request.getParameterValues("subproducte");
                String[] subQuant = request.getParameterValues("subQuant");
                if (subs != null) {
                    DAOItemOracle daoI = new DAOItemOracle();
                    DAOFormacioProducteOracle daoF = new DAOFormacioProducteOracle();
                    for (int i=0; i<subs.length; i++) {
                        String codiSub = subs[i];
                        double quant = Double.parseDouble(subQuant[i]);
                        Producte spObj = null;
                        for(Producte sp1 : subproductes) if(sp1.getCodiProducte().equals(codiSub)){spObj=sp1; break;}
                        if(spObj!=null){
                            Item itemSub = daoI.obtenirPerCodi(spObj.getcodiIntern());
                            if(itemSub==null){
                                itemSub = new Item();
                                itemSub.setcodiIntern(spObj.getcodiIntern());
                                itemSub.setTipus('P');
                                itemSub.setNom(spObj.getNom());
                                itemSub.setStock(0);
                                daoI.inserir(itemSub);
                            }
                            FormacioProducte f = new FormacioProducte();
                            f.setProducte(p);
                            f.setitem(itemSub);
                            f.setquantitat(quant);
                            daoF.inserir(f);
                        }
                    }
                }

            } else { missatge="? Error creant el producte."; }
        }
    }
%>
<!DOCTYPE html>
<html lang="ca">
<head>
    <meta charset="UTF-8">
    <title>Nou Producte</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <script>
        function afegirComponent(){
            let div=document.getElementById("componentsDiv");
            let html=`<div class="row g-2 mb-2">
                <div class="col-md-6">
                    <select name="component" class="form-select" required>
                        <option value="">--Selecciona Component--</option>
                        <% for(Component c : components){ %>
                            <option value="<%=c.getcodiComponent()%>"><%=c.getNom()%></option>
                        <% } %>
                    </select>
                </div>
                <div class="col-md-4"><input type="number" step="0.01" name="compQuant" class="form-control" placeholder="Quantitat" required></div>
                <div class="col-md-2"><button type="button" class="btn btn-danger" onclick="this.parentElement.parentElement.remove()">??</button></div>
            </div>`;
            div.insertAdjacentHTML("beforeend", html);
        }
        function afegirSubproducte(){
            let div=document.getElementById("subproductsDiv");
            let html=`<div class="row g-2 mb-2">
                <div class="col-md-6">
                    <select name="subproducte" class="form-select" required>
                        <option value="">--Selecciona Subproducte--</option>
                        <% for(Producte sp : subproductes){ %>
                            <option value="<%=sp.getCodiProducte()%>"><%=sp.getNom()%></option>
                        <% } %>
                    </select>
                </div>
                <div class="col-md-4"><input type="number" step="0.01" name="subQuant" class="form-control" placeholder="Quantitat" required></div>
                <div class="col-md-2"><button type="button" class="btn btn-danger" onclick="this.parentElement.parentElement.remove()">??</button></div>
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
    <% if (!missatge.isEmpty()) { %>
        <div class="alert alert-info text-center"><%= missatge %></div>
    <% } %>

    <h1 class="text-center mb-4">? Crear Nou Producte</h1>
    <form method="post" class="row g-3">
        <div class="col-md-6"><label>Codi Producte</label><input type="text" name="codiProducte" class="form-control" required></div>
        <div class="col-md-6"><label>Nom</label><input type="text" name="nom" class="form-control" required></div>
        <div class="col-md-6"><label>Descripció</label><input type="text" name="descripcio" class="form-control"></div>
        <div class="col-md-3"><label>Stock</label><input type="number" name="stock" class="form-control" required></div>

        <div class="col-12 mt-3">
            <h5>Components Primaris</h5>
            <div id="componentsDiv"></div>
            <button type="button" class="btn btn-primary btn-sm mt-2" onclick="afegirComponent()">? Afegir Component</button>
        </div>

        <div class="col-12 mt-3">
            <h5>Subproductes</h5>
            <div id="subproductsDiv"></div>
            <button type="button" class="btn btn-primary btn-sm mt-2" onclick="afegirSubproducte()">? Afegir Subproducte</button>
        </div>

        <div class="col-12 text-center mt-3">
            <button type="submit" class="btn btn-success">? Crear Producte</button>
            <a href="productes.jsp" class="btn btn-secondary">? Cancel·lar/Tornar enrrere</a>
        </div>
    </form>

    <%-- Botó afegir foto després de crear producte --%>
    <% if (!nouCodiProducte.isEmpty()) { %>
        <div class="text-center mt-3">
            <a href="editarProducte.jsp?codi=<%=nouCodiProducte%>" class="btn btn-primary">
                ?? Afegir Foto
            </a>
        </div>
    <% } %>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>