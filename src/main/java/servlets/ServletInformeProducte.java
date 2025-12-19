package servlets;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.Base64;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/informeProductes")
public class ServletInformeProducte extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String codiProducte = request.getParameter("codiProducte");
        if (codiProducte == null || codiProducte.isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "No s'ha passat el codi del producte");
            return;
        }

        // URL del report al JasperServer
        String informeUrl = "http://10.2.140.182:8080/jasperserver/rest_v2/reports/prova_Edu/Projecte.pdf?CODI_PRODUCTE=" + codiProducte;

        HttpURLConnection con = (HttpURLConnection) new URL(informeUrl).openConnection();
        con.setRequestMethod("GET");
        String auth = Base64.getEncoder().encodeToString("jasperadmin:jasperadmin".getBytes());
        con.setRequestProperty("Authorization", "Basic " + auth);

        int code = con.getResponseCode();
        if (code == HttpURLConnection.HTTP_OK) {
            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition",
                    "attachment; filename=\"Projecte_" + codiProducte + ".pdf\"");
            try (InputStream in = con.getInputStream();
                 OutputStream out = response.getOutputStream()) {
                byte[] buffer = new byte[4096];
                int bytesRead;
                while ((bytesRead = in.read(buffer)) != -1) {
                    out.write(buffer, 0, bytesRead);
                }
            }
        } else {
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,
                    "Error descarregant informe. Codi: " + code);
        }

        con.disconnect();
    }
}