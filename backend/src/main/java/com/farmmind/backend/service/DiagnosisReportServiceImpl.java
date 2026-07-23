package com.farmmind.backend.service;

import com.farmmind.backend.entity.Diagnosis;
import com.farmmind.backend.entity.Farm;
import com.farmmind.backend.entity.Field;
import com.farmmind.backend.entity.Role;
import com.farmmind.backend.entity.User;
import com.farmmind.backend.entity.Weather;
import com.farmmind.backend.exception.AccessDeniedException;
import com.farmmind.backend.exception.FileStorageException;
import com.farmmind.backend.exception.ResourceNotFoundException;
import com.farmmind.backend.repository.DiagnosisRepository;
import com.farmmind.backend.repository.FieldRepository;
import com.farmmind.backend.repository.UserRepository;
import com.farmmind.backend.repository.WeatherRepository;
import com.lowagie.text.Document;
import com.lowagie.text.DocumentException;
import com.lowagie.text.Element;
import com.lowagie.text.Font;
import com.lowagie.text.Image;
import com.lowagie.text.PageSize;
import com.lowagie.text.Paragraph;
import com.lowagie.text.Phrase;
import com.lowagie.text.Rectangle;
import com.lowagie.text.pdf.PdfPCell;
import com.lowagie.text.pdf.PdfPTable;
import com.lowagie.text.pdf.PdfWriter;
import java.awt.Color;
import java.io.ByteArrayOutputStream;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.format.DateTimeFormatter;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class DiagnosisReportServiceImpl implements DiagnosisReportService {

    private static final Font TITLE_FONT = new Font(Font.HELVETICA, 20, Font.BOLD, new Color(46, 125, 50));
    private static final Font SECTION_FONT = new Font(Font.HELVETICA, 13, Font.BOLD, new Color(36, 69, 38));
    private static final Font LABEL_FONT = new Font(Font.HELVETICA, 10, Font.BOLD);
    private static final Font BODY_FONT = new Font(Font.HELVETICA, 10);
    private static final Font WARNING_FONT = new Font(Font.HELVETICA, 9, Font.BOLD, new Color(130, 80, 0));
    private static final DateTimeFormatter DATE_FORMATTER = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");

    private final DiagnosisRepository diagnosisRepository;
    private final FieldRepository fieldRepository;
    private final UserRepository userRepository;
    private final WeatherRepository weatherRepository;

    @Value("${storage.uploads-dir:uploads}")
    private String uploadsDir;

    @Override
    @Transactional(readOnly = true)
    public byte[] diagnosisReport(Long diagnosisId, String userEmail) {
        User user = findUserByEmail(userEmail);
        Diagnosis diagnosis = diagnosisRepository.findById(diagnosisId)
                .orElseThrow(() -> new ResourceNotFoundException("Diagnosis not found"));
        ensureCanRead(user, diagnosis.getField().getFarm());
        return buildDiagnosisReport(diagnosis);
    }

    @Override
    @Transactional(readOnly = true)
    public byte[] fieldReport(Long fieldId, String userEmail) {
        User user = findUserByEmail(userEmail);
        Field field = fieldRepository.findById(fieldId)
                .orElseThrow(() -> new ResourceNotFoundException("Field not found"));
        ensureCanRead(user, field.getFarm());
        List<Diagnosis> diagnoses = diagnosisRepository.findByFieldId(fieldId);
        return buildFieldReport(field, diagnoses);
    }

    private byte[] buildDiagnosisReport(Diagnosis diagnosis) {
        try (ByteArrayOutputStream outputStream = new ByteArrayOutputStream()) {
            Document document = new Document(PageSize.A4, 42, 42, 42, 42);
            PdfWriter.getInstance(document, outputStream);
            document.open();

            addHeader(document, "Rapport de diagnostic IA");
            addFarmAndField(document, diagnosis.getField());
            addImage(document, diagnosis.getImageUrl());
            addDiagnosisDetails(document, diagnosis);
            addWeather(document, diagnosis.getField().getFarm());
            addRecommendations(document, diagnosis);
            addDisclaimer(document);

            document.close();
            return outputStream.toByteArray();
        } catch (Exception exception) {
            throw new FileStorageException("Unable to generate diagnosis report", exception);
        }
    }

    private byte[] buildFieldReport(Field field, List<Diagnosis> diagnoses) {
        try (ByteArrayOutputStream outputStream = new ByteArrayOutputStream()) {
            Document document = new Document(PageSize.A4, 42, 42, 42, 42);
            PdfWriter.getInstance(document, outputStream);
            document.open();

            addHeader(document, "Rapport de parcelle");
            addFarmAndField(document, field);
            addWeather(document, field.getFarm());
            diagnoses.stream()
                    .max((left, right) -> left.getDiagnosedAt().compareTo(right.getDiagnosedAt()))
                    .ifPresent(latestDiagnosis -> {
                        try {
                            addImage(document, latestDiagnosis.getImageUrl());
                            addDiagnosisDetails(document, latestDiagnosis);
                            addRecommendations(document, latestDiagnosis);
                        } catch (DocumentException exception) {
                            throw new FileStorageException("Unable to add latest diagnosis to field report", exception);
                        }
                    });
            addSectionTitle(document, "Diagnostics enregistres");
            if (diagnoses.isEmpty()) {
                document.add(new Paragraph("Aucun diagnostic enregistre pour cette parcelle.", BODY_FONT));
            } else {
                PdfPTable table = new PdfPTable(new float[]{2.2f, 1f, 1.4f});
                table.setWidthPercentage(100);
                addTableHeader(table, "Maladie");
                addTableHeader(table, "Confiance");
                addTableHeader(table, "Date");
                diagnoses.stream()
                        .sorted((left, right) -> right.getDiagnosedAt().compareTo(left.getDiagnosedAt()))
                        .forEach(diagnosis -> {
                            addTableCell(table, safe(diagnosis.getDiseaseName()));
                            addTableCell(table, formatPercent(diagnosis.getConfidence()));
                            addTableCell(table, diagnosis.getDiagnosedAt() == null
                                    ? "-"
                                    : diagnosis.getDiagnosedAt().format(DATE_FORMATTER));
                        });
                document.add(table);
            }
            addDisclaimer(document);

            document.close();
            return outputStream.toByteArray();
        } catch (Exception exception) {
            throw new FileStorageException("Unable to generate field report", exception);
        }
    }

    private void addHeader(Document document, String title) throws DocumentException {
        PdfPTable header = new PdfPTable(new float[]{1f, 4f});
        header.setWidthPercentage(100);
        PdfPCell logoCell = new PdfPCell(new Phrase("FM", new Font(Font.HELVETICA, 18, Font.BOLD, Color.WHITE)));
        logoCell.setBackgroundColor(new Color(46, 125, 50));
        logoCell.setHorizontalAlignment(Element.ALIGN_CENTER);
        logoCell.setVerticalAlignment(Element.ALIGN_MIDDLE);
        logoCell.setFixedHeight(48);
        logoCell.setBorder(Rectangle.NO_BORDER);
        header.addCell(logoCell);

        PdfPCell titleCell = new PdfPCell();
        titleCell.setBorder(Rectangle.NO_BORDER);
        titleCell.addElement(new Paragraph("FarmMind AI", TITLE_FONT));
        titleCell.addElement(new Paragraph(title, BODY_FONT));
        header.addCell(titleCell);
        document.add(header);
        document.add(new Paragraph(" "));
    }

    private void addFarmAndField(Document document, Field field) throws DocumentException {
        addSectionTitle(document, "Contexte agricole");
        PdfPTable table = new PdfPTable(new float[]{1.4f, 3f});
        table.setWidthPercentage(100);
        addInfoRow(table, "Exploitation", field.getFarm().getName());
        addInfoRow(table, "Localisation", field.getFarm().getLocation());
        addInfoRow(table, "Parcelle", field.getName());
        addInfoRow(table, "Culture", field.getCropType());
        addInfoRow(table, "Surface", field.getAreaHectares() == null ? null : field.getAreaHectares() + " ha");
        document.add(table);
        document.add(new Paragraph(" "));
    }

    private void addDiagnosisDetails(Document document, Diagnosis diagnosis) throws DocumentException {
        addSectionTitle(document, "Resultat du diagnostic");
        PdfPTable table = new PdfPTable(new float[]{1.4f, 3f});
        table.setWidthPercentage(100);
        addInfoRow(table, "Maladie", diagnosis.getDiseaseName());
        addInfoRow(table, "Confiance", formatPercent(diagnosis.getConfidence()));
        addInfoRow(table, "Description", diagnosis.getDescription());
        addInfoRow(table, "Traitement", diagnosis.getTreatment());
        addInfoRow(table, "Date", diagnosis.getDiagnosedAt() == null ? null : diagnosis.getDiagnosedAt().format(DATE_FORMATTER));
        document.add(table);
        document.add(new Paragraph(" "));
    }

    private void addWeather(Document document, Farm farm) throws DocumentException {
        addSectionTitle(document, "Meteo disponible");
        Weather weather = weatherRepository.findFirstByFarmIdOrderByRecordedAtDesc(farm.getId()).orElse(null);
        if (weather == null) {
            document.add(new Paragraph("Aucune meteo enregistree pour cette exploitation.", BODY_FONT));
            document.add(new Paragraph(" "));
            return;
        }

        PdfPTable table = new PdfPTable(new float[]{1.4f, 3f});
        table.setWidthPercentage(100);
        addInfoRow(table, "Temperature", formatDecimal(weather.getTemperatureCelsius()) + " °C");
        addInfoRow(table, "Humidite", formatDecimal(weather.getHumidityPercentage()) + " %");
        addInfoRow(table, "Vent", formatDecimal(weather.getWindSpeedKmh()) + " km/h");
        addInfoRow(table, "Pluie", formatDecimal(weather.getRainfallMillimeters()) + " mm");
        addInfoRow(table, "Description", weather.getDescription());
        addInfoRow(table, "Date", weather.getRecordedAt() == null ? null : weather.getRecordedAt().format(DATE_FORMATTER));
        document.add(table);
        document.add(new Paragraph(" "));
    }

    private void addImage(Document document, String imageUrl) throws DocumentException {
        Path imagePath = resolveImagePath(imageUrl);
        if (imagePath == null || !Files.exists(imagePath)) {
            return;
        }

        try {
            addSectionTitle(document, "Image analysee");
            Image image = Image.getInstance(imagePath.toAbsolutePath().toString());
            image.scaleToFit(420, 220);
            image.setAlignment(Element.ALIGN_CENTER);
            document.add(image);
            document.add(new Paragraph(" "));
        } catch (Exception ignored) {
            document.add(new Paragraph("Image indisponible dans le rapport.", BODY_FONT));
        }
    }

    private void addRecommendations(Document document, Diagnosis diagnosis) throws DocumentException {
        addSectionTitle(document, "Recommandations");
        String treatment = safe(diagnosis.getTreatment());
        document.add(new Paragraph(treatment.isBlank()
                ? "Surveillez la parcelle, comparez avec les symptomes terrain et consultez un conseiller agricole si le doute persiste."
                : treatment, BODY_FONT));
        document.add(new Paragraph("Maintenez un historique des analyses, controlez l'humidite, inspectez les feuilles touchees et isolez les zones suspectes si necessaire.", BODY_FONT));
        document.add(new Paragraph(" "));
    }

    private void addDisclaimer(Document document) throws DocumentException {
        Paragraph warning = new Paragraph(
                "Avertissement : ce diagnostic IA est une aide a la decision. Il ne remplace pas l'avis d'un expert agricole qualifie.",
                WARNING_FONT
        );
        warning.setSpacingBefore(12);
        document.add(warning);
    }

    private void addSectionTitle(Document document, String title) throws DocumentException {
        Paragraph paragraph = new Paragraph(title, SECTION_FONT);
        paragraph.setSpacingBefore(8);
        paragraph.setSpacingAfter(8);
        document.add(paragraph);
    }

    private void addInfoRow(PdfPTable table, String label, String value) {
        addLabelCell(table, label);
        addTableCell(table, safe(value).isBlank() ? "-" : value);
    }

    private void addLabelCell(PdfPTable table, String value) {
        PdfPCell cell = new PdfPCell(new Phrase(value, LABEL_FONT));
        cell.setBackgroundColor(new Color(232, 240, 229));
        cell.setPadding(8);
        table.addCell(cell);
    }

    private void addTableHeader(PdfPTable table, String value) {
        PdfPCell cell = new PdfPCell(new Phrase(value, LABEL_FONT));
        cell.setBackgroundColor(new Color(214, 232, 210));
        cell.setPadding(8);
        table.addCell(cell);
    }

    private void addTableCell(PdfPTable table, String value) {
        PdfPCell cell = new PdfPCell(new Phrase(safe(value), BODY_FONT));
        cell.setPadding(8);
        table.addCell(cell);
    }

    private Path resolveImagePath(String imageUrl) {
        if (imageUrl == null || imageUrl.isBlank() || imageUrl.startsWith("http")) {
            return null;
        }

        String normalized = imageUrl.startsWith("/") ? imageUrl.substring(1) : imageUrl;
        if (normalized.startsWith("uploads/")) {
            return Path.of(normalized);
        }

        return Path.of(uploadsDir).resolve(normalized).normalize();
    }

    private void ensureCanRead(User user, Farm farm) {
        boolean owner = farm.getUser().getEmail().equals(user.getEmail());
        boolean advisor = user.getRole() == Role.ADVISOR
                && farm.getAdvisor() != null
                && farm.getAdvisor().getEmail().equals(user.getEmail());
        boolean admin = user.getRole() == Role.ADMIN;
        if (!owner && !advisor && !admin) {
            throw new AccessDeniedException("Access denied to diagnosis report");
        }
    }

    private User findUserByEmail(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
    }

    private String formatPercent(BigDecimal value) {
        return value == null ? "-" : value.stripTrailingZeros().toPlainString() + " %";
    }

    private String formatDecimal(BigDecimal value) {
        return value == null ? "-" : value.stripTrailingZeros().toPlainString();
    }

    private String safe(String value) {
        return value == null ? "" : value;
    }
}
