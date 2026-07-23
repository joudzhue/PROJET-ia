package com.farmmind.backend.dto;

import java.math.BigDecimal;
import java.time.LocalDate;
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
public class WeatherForecastResponse {

    private LocalDate date;

    private BigDecimal temperatureMinCelsius;

    private BigDecimal temperatureMaxCelsius;

    private BigDecimal humidityPercentage;

    private BigDecimal rainfallMillimeters;

    private BigDecimal windSpeedKmh;

    private String description;

    private String iconCode;
}
