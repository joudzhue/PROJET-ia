package com.farmmind.backend.dto;

import java.math.BigDecimal;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class AiDiagnosisResponse {

    private String diseaseName;
    private BigDecimal confidence;
    private String description;
    private String treatment;
}
