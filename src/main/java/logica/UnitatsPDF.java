/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package logica;

import com.itextpdf.text.Document;
import com.itextpdf.text.DocumentException;
import com.itextpdf.text.Paragraph;
import com.itextpdf.text.pdf.PdfWriter;
import dao.oracle.DAOUnitatMesuraOracle;
import model.UnitatMesura;
import java.io.OutputStream;
import java.util.List;

public class UnitatsPDF {

    public static void generarPDF(OutputStream out) throws DocumentException {
        DAOUnitatMesuraOracle dao = new DAOUnitatMesuraOracle();
        List<UnitatMesura> unitats = dao.llistarTots();

        Document document = new Document();
        PdfWriter.getInstance(document, out);
        document.open();

        document.add(new Paragraph("Llistat d'Unitats de Mesura"));
        document.add(new Paragraph("------------------------------------------------------"));
        document.add(new Paragraph(" "));

        for (UnitatMesura u : unitats) {
            document.add(new Paragraph(u.getCodi() + " - " + u.getNom()));
        }

        document.addAuthor("David Díaz");
        document.close();
    }
}
