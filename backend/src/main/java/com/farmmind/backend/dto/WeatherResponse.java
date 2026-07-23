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
public class WeatherResponse {

    private Long id;
    private Long farmId;
    private String farmName;
    private BigDecimal temperatureCelsius;
    private BigDecimal humidityPercentage;
    private BigDecimal windSpeedKmh;
    private BigDecimal rainfallMillimeters;
    private String description;
    private String iconCode;
    private String provider;
    private LocalDateTime recordedAt;
}
