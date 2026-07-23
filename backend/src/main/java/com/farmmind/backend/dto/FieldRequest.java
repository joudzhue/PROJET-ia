package com.farmmind.backend.dto;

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
public class FieldRequest {

    @NotBlank
    @Size(max = 150)
    private String name;

    @DecimalMin(value = "0.0", inclusive = false)
    private BigDecimal areaHectares;

    @Size(max = 100)
    private String cropType;
}
