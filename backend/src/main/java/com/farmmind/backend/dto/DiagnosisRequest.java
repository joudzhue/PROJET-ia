package com.farmmind.backend.dto;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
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
public class DiagnosisRequest {

    @Size(max = 500)
    private String imageUrl;

    @NotBlank
    @Size(max = 150)
    private String diseaseName;

    @DecimalMin("0.0")
    @DecimalMax("100.0")
    private BigDecimal confidence;

    private String description;

    private String treatment;
}
