package com.farmmind.backend.controller;

import com.farmmind.backend.dto.DiagnosisRequest;
import com.farmmind.backend.dto.DiagnosisResponse;
import com.farmmind.backend.service.DiagnosisReportService;
import com.farmmind.backend.service.DiagnosisService;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import jakarta.validation.Valid;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequiredArgsConstructor
@ApiResponses({
        @ApiResponse(responseCode = "403", description = "Access denied: resource belongs to another user")
})
public class DiagnosisController {

    private final DiagnosisService diagnosisService;
    private final DiagnosisReportService diagnosisReportService;

    @GetMapping("/api/diagnoses")
    public ResponseEntity<List<DiagnosisResponse>> findAll(Authentication authentication) {
        return ResponseEntity.ok(diagnosisService.findAll(authentication.getName()));
    }

    @GetMapping("/api/diagnoses/{id}")
    public ResponseEntity<DiagnosisResponse> findById(
            @PathVariable Long id,
            Authentication authentication
    ) {
        return ResponseEntity.ok(diagnosisService.findById(id, authentication.getName()));
    }

    @GetMapping(
            value = "/api/diagnoses/{id}/report.pdf",
            produces = MediaType.APPLICATION_PDF_VALUE
    )
    public ResponseEntity<byte[]> diagnosisReport(
            @PathVariable Long id,
            Authentication authentication
    ) {
        byte[] pdf = diagnosisReportService.diagnosisReport(id, authentication.getName());
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=diagnosis-" + id + "-report.pdf")
                .contentType(MediaType.APPLICATION_PDF)
                .body(pdf);
    }

    @GetMapping("/api/fields/{fieldId}/diagnoses")
    public ResponseEntity<List<DiagnosisResponse>> findByFieldId(
            @PathVariable Long fieldId,
            Authentication authentication
    ) {
        return ResponseEntity.ok(diagnosisService.findByFieldId(fieldId, authentication.getName()));
    }

    @GetMapping(
            value = "/api/fields/{fieldId}/report.pdf",
            produces = MediaType.APPLICATION_PDF_VALUE
    )
    public ResponseEntity<byte[]> fieldReport(
            @PathVariable Long fieldId,
            Authentication authentication
    ) {
        byte[] pdf = diagnosisReportService.fieldReport(fieldId, authentication.getName());
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=field-" + fieldId + "-report.pdf")
                .contentType(MediaType.APPLICATION_PDF)
                .body(pdf);
    }

    @PostMapping("/api/fields/{fieldId}/diagnoses")
    public ResponseEntity<DiagnosisResponse> create(
            @PathVariable Long fieldId,
            @Valid @RequestBody DiagnosisRequest request,
            Authentication authentication
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(diagnosisService.create(fieldId, request, authentication.getName()));
    }

    @PostMapping(
            value = "/api/fields/{fieldId}/diagnoses/analyze",
            consumes = org.springframework.http.MediaType.MULTIPART_FORM_DATA_VALUE
    )
    public ResponseEntity<DiagnosisResponse> analyze(
            @PathVariable Long fieldId,
            @RequestPart("image") MultipartFile image,
            Authentication authentication
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(diagnosisService.analyze(fieldId, image, authentication.getName()));
    }

    @DeleteMapping("/api/diagnoses/{id}")
    public ResponseEntity<Void> delete(
            @PathVariable Long id,
            Authentication authentication
    ) {
        diagnosisService.delete(id, authentication.getName());
        return ResponseEntity.noContent().build();
    }
}
