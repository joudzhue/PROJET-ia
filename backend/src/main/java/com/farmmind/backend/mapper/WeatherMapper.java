package com.farmmind.backend.mapper;

import com.farmmind.backend.dto.WeatherResponse;
import com.farmmind.backend.entity.Weather;
import org.springframework.stereotype.Component;

@Component
public class WeatherMapper {

    public WeatherResponse toResponse(Weather weather) {
        return WeatherResponse.builder()
                .id(weather.getId())
                .farmId(weather.getFarm().getId())
                .farmName(weather.getFarm().getName())
                .temperatureCelsius(weather.getTemperatureCelsius())
                .humidityPercentage(weather.getHumidityPercentage())
                .windSpeedKmh(weather.getWindSpeedKmh())
                .rainfallMillimeters(weather.getRainfallMillimeters())
                .description(weather.getDescription())
                .iconCode(weather.getIconCode())
                .provider(weather.getProvider())
                .recordedAt(weather.getRecordedAt())
                .build();
    }
}
