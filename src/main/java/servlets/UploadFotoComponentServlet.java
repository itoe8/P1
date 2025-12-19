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
public class UploadFotoComponentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String codiComponent = request.getParameter("codiComponent");
        if (codiComponent == null || codiComponent.isEmpty()) {
            response.getWriter().println("Component no indicat!");
            return;
        }

        Part fotoPart = request.getPart("foto");
        if (fotoPart == null || fotoPart.getSize() == 0) {
            response.getWriter().println("No s'ha seleccionat cap imatge!");
            return;
        }

        InputStream fotoInputStream = fotoPart.getInputStream();

        try (Connection conn = DriverManager.getConnection(
                "jdbc:oracle:thin:@10.2.140.182:1521/XEPDB1",
                "alumne",
                "alumne");
             PreparedStatement ps = conn.prepareStatement("UPDATE ITEM SET FOTO=? WHERE CODI_ITEM=?")) {

            ps.setBlob(1, fotoInputStream);
            ps.setString(2, codiComponent);

            int updated = ps.executeUpdate();
            if (updated > 0) {
                response.sendRedirect("editarComponent.jsp?codiComponent=" + codiComponent);
            } else {
                response.getWriter().println("No s'ha trobat el component per actualitzar la foto.");
            }

        } catch (SQLException e) {
            e.printStackTrace();
            response.getWriter().println("Error BD: " + e.getMessage());
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String codiComponent = request.getParameter("codiComponent");
        if (codiComponent != null) {
            response.sendRedirect("editarComponent.jsp?codiComponent=" + codiComponent);
        } else {
            response.sendRedirect("components.jsp");
        }
    }
}