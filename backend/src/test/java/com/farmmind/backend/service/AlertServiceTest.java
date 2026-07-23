package com.farmmind.backend.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.farmmind.backend.dto.AlertResponse;
import com.farmmind.backend.entity.Alert;
import com.farmmind.backend.entity.Diagnosis;
import com.farmmind.backend.entity.Farm;
import com.farmmind.backend.entity.Weather;
import com.farmmind.backend.exception.AccessDeniedException;
import com.farmmind.backend.mapper.AlertMapper;
import com.farmmind.backend.repository.AlertRepository;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class AlertServiceTest {

    private static final String USER_EMAIL = "owner@farmmind.test";
    private static final String OTHER_EMAIL = "other@farmmind.test";

    private final AlertRepository alertRepository = mock(AlertRepository.class);
    private final AlertService alertService = new AlertServiceImpl(
            alertRepository,
            new AlertMapper()
    );

    @Test
    void findUnreadReturnsConnectedUsersAlerts() {
        Alert alert = alert(1L, USER_EMAIL, false);
        when(alertRepository.findByFarmUserEmailAndIsReadFalseOrderByCreatedAtDesc(USER_EMAIL))
                .thenReturn(List.of(alert));

        List<AlertResponse> response = alertService.findUnread(USER_EMAIL);

        assertThat(response).hasSize(1);
        assertThat(response.getFirst().isRead()).isFalse();
    }

    @Test
    void markAsReadRejectsAnotherUsersAlert() {
        when(alertRepository.findById(1L)).thenReturn(Optional.of(alert(1L, OTHER_EMAIL, false)));

        assertThatThrownBy(() -> alertService.markAsRead(1L, USER_EMAIL))
                .isInstanceOf(AccessDeniedException.class);
    }

    @Test
    void weatherThresholdCreatesAlert() {
        Weather weather = Weather.builder()
                .farm(FarmServiceTest.farm(1L, USER_EMAIL, "Farm"))
                .humidityPercentage(BigDecimal.valueOf(85))
                .temperatureCelsius(BigDecimal.valueOf(25))
                .windSpeedKmh(BigDecimal.valueOf(10))
                .rainfallMillimeters(BigDecimal.ZERO)
                .recordedAt(LocalDateTime.now())
                .build();

        alertService.evaluateWeather(weather);

        verify(alertRepository).save(any(Alert.class));
    }

    @Test
    void duplicateWeatherAlertIsIgnored() {
        Weather weather = Weather.builder()
                .farm(FarmServiceTest.farm(1L, USER_EMAIL, "Farm"))
                .humidityPercentage(BigDecimal.valueOf(85))
                .temperatureCelsius(BigDecimal.valueOf(25))
                .windSpeedKmh(BigDecimal.valueOf(10))
                .rainfallMillimeters(BigDecimal.ZERO)
                .recordedAt(LocalDateTime.now())
                .build();
        when(alertRepository.existsDuplicate(
                org.mockito.ArgumentMatchers.eq(1L),
                org.mockito.ArgumentMatchers.isNull(),
                org.mockito.ArgumentMatchers.isNull(),
                org.mockito.ArgumentMatchers.eq("WEATHER"),
                org.mockito.ArgumentMatchers.eq("Risque fongique"),
                any(LocalDateTime.class)
        )).thenReturn(true);

        alertService.evaluateWeather(weather);

        verify(alertRepository, never()).save(any(Alert.class));
    }

    @Test
    void diagnosisCreatesCriticalAlert() {
        Diagnosis diagnosis = Diagnosis.builder()
                .id(9L)
                .diseaseName("Late blight")
                .confidence(BigDecimal.valueOf(91))
                .field(FieldServiceTest.field(2L, USER_EMAIL, "Tomatoes"))
                .diagnosedAt(LocalDateTime.now())
                .build();

        alertService.evaluateDiagnosis(diagnosis);

        verify(alertRepository, org.mockito.Mockito.atLeastOnce()).save(any(Alert.class));
    }

    private static Alert alert(Long id, String ownerEmail, boolean isRead) {
        return Alert.builder()
                .id(id)
                .type("WEATHER")
                .severity("WARNING")
                .title("Risque fongique")
                .message("Humidite elevee")
                .isRead(isRead)
                .createdAt(LocalDateTime.now())
                .farm(FarmServiceTest.farm(1L, ownerEmail, "Farm"))
                .build();
    }
}
