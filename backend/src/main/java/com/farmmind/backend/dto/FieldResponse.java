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
public class FieldResponse {

    private Long id;
    private String name;
    private BigDecimal areaHectares;
    private String cropType;
    private LocalDateTime createdAt;
    private Long farmId;
    private String farmName;
}
