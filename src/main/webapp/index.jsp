<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page session="true" %>

<!DOCTYPE html>
<html lang="ca">
<head>
    <meta charset="UTF-8">
    <title>Login</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
</head>
<body class="bg-light">

<div class="container mt-5" style="max-width:400px;">
    <div class="card shadow">
        <div class="card-body">
            <h3 class="text-center mb-4">🔐 Inicia Sessió</h3>

            <%
                String missatge = null;

                if ("POST".equalsIgnoreCase(request.getMethod())) {
                    String usuari = request.getParameter("usuari");
                    String password = request.getParameter("password");

                    if ("admin".equals(usuari) && "admin".equals(password)) {
                        // Guardem usuari a sessió
                        session.setAttribute("usuariSessio", "admin");
                        response.sendRedirect("home.jsp");
                        return;
                    } else {
                        missatge = "❌ Usuari o contrasenya incorrectes";
                    }
                }
            %>

            <% if (missatge != null) { %>
                <div class="alert alert-danger text-center">
                    <%= missatge %>
                </div>
            <% } %>

            <form method="post">
                <div class="mb-3">
                    <label class="form-label">Usuari</label>
                    <input type="text" name="usuari" class="form-control" required>
                </div>

                <div class="mb-3">
                    <label class="form-label">Contrasenya</label>
                    <input type="password" name="password" class="form-control" required>
                </div>

                <div class="d-grid">
                    <button type="submit" class="btn btn-primary">Entrar</button>
                </div>
            </form>
        </div>
    </div>
</div>

</body>
</html>