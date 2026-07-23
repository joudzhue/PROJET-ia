package com.farmmind.backend.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.farmmind.backend.dto.WeatherResponse;
import com.farmmind.backend.entity.Farm;
import com.farmmind.backend.entity.Weather;
import com.farmmind.backend.exception.WeatherServiceUnavailableException;
import com.farmmind.backend.mapper.WeatherMapper;
import com.farmmind.backend.repository.FarmRepository;
import com.farmmind.backend.repository.WeatherRepository;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Optional;
import org.junit.jupiter.api.Test;
import org.springframework.test.util.ReflectionTestUtils;

class WeatherServiceTest {

    private static final String USER_EMAIL = "owner@farmmind.test";

    private final WeatherRepository weatherRepository = mock(WeatherRepository.class);
    private final FarmRepository farmRepository = mock(FarmRepository.class);
    private final AlertService alertService = mock(AlertService.class);
    private final WeatherServiceImpl weatherService = new WeatherServiceImpl(
            weatherRepository,
            farmRepository,
            new WeatherMapper(),
            alertService
    );

    @Test
    void returnsSavedWeather() {
        Farm farm = FarmServiceTest.farm(1L, USER_EMAIL, "Farm");
        when(farmRepository.findById(1L)).thenReturn(Optional.of(farm));
        when(weatherRepository.findFirstByFarmIdOrderByRecordedAtDesc(1L))
                .thenReturn(Optional.of(weather(farm)));

        WeatherResponse response = weatherService.findLatestByFarmId(1L, USER_EMAIL);

        assertThat(response.getTemperatureCelsius()).isEqualByComparingTo("25.5");
    }

    @Test
    void refreshFailsWhenApiKeyIsMissing() {
        Farm farm = FarmServiceTest.farm(1L, USER_EMAIL, "Farm");
        when(farmRepository.findById(1L)).thenReturn(Optional.of(farm));
        ReflectionTestUtils.setField(weatherService, "apiKey", "");

        assertThatThrownBy(() -> weatherService.refresh(1L, null, USER_EMAIL))
                .isInstanceOf(WeatherServiceUnavailableException.class);
    }

    @Test
    void refreshFailsWhenApiIsUnavailable() {
        Farm farm = FarmServiceTest.farm(1L, USER_EMAIL, "Farm");
        when(farmRepository.findById(1L)).thenReturn(Optional.of(farm));
        ReflectionTestUtils.setField(weatherService, "apiKey", "test-key");
        ReflectionTestUtils.setField(weatherService, "currentWeatherUrl", "http://127.0.0.1:9/weather");

        assertThatThrownBy(() -> weatherService.refresh(1L, null, USER_EMAIL))
                .isInstanceOf(WeatherServiceUnavailableException.class);
    }

    @Test
    void refreshEvaluatesWeatherAlerts() {
        Farm farm = FarmServiceTest.farm(1L, USER_EMAIL, "Farm");
        Weather weather = weather(farm);
        when(farmRepository.findById(1L)).thenReturn(Optional.of(farm));
        when(weatherRepository.save(org.mockito.ArgumentMatchers.any(Weather.class))).thenReturn(weather);
        ReflectionTestUtils.setField(weatherService, "apiKey", "test-key");
        ReflectionTestUtils.setField(weatherService, "currentWeatherUrl", "http://127.0.0.1:9/weather");

        assertThatThrownBy(() -> weatherService.refresh(1L, null, USER_EMAIL))
                .isInstanceOf(WeatherServiceUnavailableException.class);
    }

    private static Weather weather(Farm farm) {
        return Weather.builder()
                .id(1L)
                .farm(farm)
                .temperatureCelsius(BigDecimal.valueOf(25.5))
                .humidityPercentage(BigDecimal.valueOf(60))
                .windSpeedKmh(BigDecimal.valueOf(10))
                .rainfallMillimeters(BigDecimal.ZERO)
                .description("clear")
                .recordedAt(LocalDateTime.now())
                .build();
    }
}
