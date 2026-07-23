package com.farmmind.backend.dto;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DiagnosisResponse {

    private Long id;
    private String imageUrl;
    private String diseaseName;
    private BigDecimal confidence;
    private String description;
    private String treatment;
    private LocalDateTime diagnosedAt;
    private Long fieldId;
    private String fieldName;
}
