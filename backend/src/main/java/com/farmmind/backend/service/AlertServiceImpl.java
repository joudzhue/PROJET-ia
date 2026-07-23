package com.farmmind.backend.service;

import com.farmmind.backend.dto.AlertResponse;
import com.farmmind.backend.entity.Alert;
import com.farmmind.backend.entity.Diagnosis;
import com.farmmind.backend.entity.Farm;
import com.farmmind.backend.entity.Field;
import com.farmmind.backend.entity.Weather;
import com.farmmind.backend.exception.AccessDeniedException;
import com.farmmind.backend.exception.ResourceNotFoundException;
import com.farmmind.backend.mapper.AlertMapper;
import com.farmmind.backend.repository.AlertRepository;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class AlertServiceImpl implements AlertService {

    private static final String TYPE_WEATHER = "WEATHER";
    private static final String TYPE_DIAGNOSIS = "DIAGNOSIS";
    private static final String SEVERITY_WARNING = "WARNING";
    private static final String SEVERITY_CRITICAL = "CRITICAL";
    private static final BigDecimal HUMIDITY_RISK = BigDecimal.valueOf(80);
    private static final BigDecimal CRITICAL_TEMPERATURE = BigDecimal.valueOf(38);
    private static final BigDecimal STRONG_WIND = BigDecimal.valueOf(50);
    private static final BigDecimal HEAVY_RAIN = BigDecimal.valueOf(30);
    private static final BigDecimal DIAGNOSIS_CONFIDENCE = BigDecimal.valueOf(85);

    private final AlertRepository alertRepository;
    private final AlertMapper alertMapper;

    @Override
    @Transactional(readOnly = true)
    public List<AlertResponse> findAll(String userEmail) {
        return alertRepository.findByFarmUserEmailOrderByCreatedAtDesc(userEmail)
                .stream()
                .map(alertMapper::toResponse)
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public List<AlertResponse> findUnread(String userEmail) {
        return alertRepository.findByFarmUserEmailAndIsReadFalseOrderByCreatedAtDesc(userEmail)
                .stream()
                .map(alertMapper::toResponse)
                .toList();
    }

    @Override
    @Transactional
    public AlertResponse markAsRead(Long id, String userEmail) {
        Alert alert = findOwnedAlert(id, userEmail);
        alert.setRead(true);
        return alertMapper.toResponse(alertRepository.save(alert));
    }

    @Override
    @Transactional
    public void markAllAsRead(String userEmail) {
        List<Alert> alerts = alertRepository.findByFarmUserEmailAndIsReadFalseOrderByCreatedAtDesc(userEmail);
        alerts.forEach(alert -> alert.setRead(true));
        alertRepository.saveAll(alerts);
    }

    @Override
    @Transactional
    public void delete(Long id, String userEmail) {
        Alert alert = findOwnedAlert(id, userEmail);
        alertRepository.delete(alert);
    }

    @Override
    @Transactional
    public void evaluateWeather(Weather weather) {
        Farm farm = weather.getFarm();
        createIfThresholdReached(
                farm,
                null,
                null,
                TYPE_WEATHER,
                SEVERITY_WARNING,
                "Risque fongique",
                "Humidite elevee detectee sur " + farm.getName() + ". Surveillez les maladies fongiques.",
                weather.getHumidityPercentage(),
                HUMIDITY_RISK
        );
        createIfThresholdReached(
                farm,
                null,
                null,
                TYPE_WEATHER,
                SEVERITY_CRITICAL,
                "Chaleur critique",
                "Temperature critique detectee sur " + farm.getName() + ". Protegez les cultures sensibles.",
                weather.getTemperatureCelsius(),
                CRITICAL_TEMPERATURE
        );
        createIfThresholdReached(
                farm,
                null,
                null,
                TYPE_WEATHER,
                SEVERITY_WARNING,
                "Vent fort",
                "Vent fort detecte sur " + farm.getName() + ". Verifiez les protections et supports.",
                weather.getWindSpeedKmh(),
                STRONG_WIND
        );
        createIfThresholdReached(
                farm,
                null,
                null,
                TYPE_WEATHER,
                SEVERITY_WARNING,
                "Fortes precipitations",
                "Fortes precipitations detectees sur " + farm.getName() + ". Surveillez le drainage.",
                weather.getRainfallMillimeters(),
                HEAVY_RAIN
        );
    }

    @Override
    @Transactional
    public void evaluateDiagnosis(Diagnosis diagnosis) {
        Field field = diagnosis.getField();
        Farm farm = field.getFarm();
        if (isHealthyDiagnosis(diagnosis)) {
            return;
        }

        if (isGreaterThanOrEqual(diagnosis.getConfidence(), DIAGNOSIS_CONFIDENCE)) {
            createIfNotDuplicate(
                    farm,
                    field,
                    diagnosis,
                    TYPE_DIAGNOSIS,
                    SEVERITY_WARNING,
                    "Diagnostic malade confirme",
                    "Maladie detectee sur " + field.getName() + " avec une confiance de "
                            + diagnosis.getConfidence() + "%."
            );
        }

        if (isCriticalDisease(diagnosis.getDiseaseName())) {
            createIfNotDuplicate(
                    farm,
                    field,
                    diagnosis,
                    TYPE_DIAGNOSIS,
                    SEVERITY_CRITICAL,
                    "Maladie critique detectee",
                    "Maladie critique detectee : " + diagnosis.getDiseaseName() + ". Intervention recommandee."
            );
        }
    }

    private void createIfThresholdReached(
            Farm farm,
            Field field,
            Diagnosis diagnosis,
            String type,
            String severity,
            String title,
            String message,
            BigDecimal value,
            BigDecimal threshold
    ) {
        if (isGreaterThanOrEqual(value, threshold)) {
            createIfNotDuplicate(farm, field, diagnosis, type, severity, title, message);
        }
    }

    private void createIfNotDuplicate(
            Farm farm,
            Field field,
            Diagnosis diagnosis,
            String type,
            String severity,
            String title,
            String message
    ) {
        Long fieldId = field == null ? null : field.getId();
        Long diagnosisId = diagnosis == null ? null : diagnosis.getId();
        boolean alreadyExists = alertRepository.existsDuplicate(
                farm.getId(),
                fieldId,
                diagnosisId,
                type,
                title,
                LocalDateTime.now().minusHours(24)
        );
        if (alreadyExists) {
            return;
        }

        alertRepository.save(Alert.builder()
                .type(type)
                .severity(severity)
                .title(title)
                .message(message)
                .isRead(false)
                .createdAt(LocalDateTime.now())
                .farm(farm)
                .field(field)
                .diagnosis(diagnosis)
                .build());
    }

    private Alert findOwnedAlert(Long id, String userEmail) {
        Alert alert = alertRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Alert not found"));
        if (!alert.getFarm().getUser().getEmail().equals(userEmail)) {
            throw new AccessDeniedException("Access denied to alert");
        }
        return alert;
    }

    private boolean isGreaterThanOrEqual(BigDecimal value, BigDecimal threshold) {
        return value != null && value.compareTo(threshold) >= 0;
    }

    private boolean isHealthyDiagnosis(Diagnosis diagnosis) {
        String diseaseName = diagnosis.getDiseaseName();
        return diseaseName != null && diseaseName.toLowerCase().contains("healthy");
    }

    private boolean isCriticalDisease(String diseaseName) {
        if (diseaseName == null) {
            return false;
        }
        String normalized = diseaseName.toLowerCase();
        return normalized.contains("late blight")
                || normalized.contains("mildiou")
                || normalized.contains("bacterial")
                || normalized.contains("virus")
                || normalized.contains("wilt")
                || normalized.contains("rot");
    }
}
