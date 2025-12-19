package servlets;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;

@MultipartConfig(maxFileSize = 1024 * 1024 * 10) // 10 MB
public class UploadFotoProducteServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String codiProducte = request.getParameter("codiProducte");
        if (codiProducte == null || codiProducte.isEmpty()) {
            response.getWriter().println("Producte no indicat!");
            return;
        }

        Part fotoPart = request.getPart("foto");
        if (fotoPart == null || fotoPart.getSize() == 0) {
            response.getWriter().println("No s'ha seleccionat cap imatge!");
            return;
        }

        try (
            Connection conn = DriverManager.getConnection(
                "jdbc:oracle:thin:@10.2.140.182:1521/XEPDB1",
                "alumne",
                "alumne"
            );
            InputStream fotoInputStream = fotoPart.getInputStream();
            PreparedStatement ps = conn.prepareStatement(
                "UPDATE ITEM SET FOTO=? WHERE CODI_ITEM=?"
            )
        ) {
            ps.setBlob(1, fotoInputStream);
            ps.setString(2, codiProducte);
            ps.executeUpdate();

            response.sendRedirect(
                "editarProducte.jsp?codiProducte=" + codiProducte
            );

        } catch (SQLException e) {
            e.printStackTrace();
            response.getWriter().println("Error BD: " + e.getMessage());
        }
    }
}