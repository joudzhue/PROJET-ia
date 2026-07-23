package com.farmmind.backend.service;

import com.farmmind.backend.dto.AlertResponse;
import com.farmmind.backend.dto.DashboardSummaryResponse;
import com.farmmind.backend.dto.DiagnosisResponse;
import com.farmmind.backend.dto.DiseaseStatResponse;
import com.farmmind.backend.dto.FarmResponse;
import com.farmmind.backend.dto.MonthlyDiagnosisResponse;
import com.farmmind.backend.dto.WeatherResponse;
import com.farmmind.backend.entity.Alert;
import com.farmmind.backend.entity.Diagnosis;
import com.farmmind.backend.entity.Farm;
import com.farmmind.backend.entity.Field;
import com.farmmind.backend.entity.Weather;
import com.farmmind.backend.exception.AccessDeniedException;
import com.farmmind.backend.mapper.AlertMapper;
import com.farmmind.backend.mapper.DiagnosisMapper;
import com.farmmind.backend.mapper.FarmMapper;
import com.farmmind.backend.mapper.WeatherMapper;
import com.farmmind.backend.repository.AlertRepository;
import com.farmmind.backend.repository.DiagnosisRepository;
import com.farmmind.backend.repository.FarmRepository;
import com.farmmind.backend.repository.FieldRepository;
import com.farmmind.backend.repository.WeatherRepository;
import java.math.BigDecimal;
import java.time.YearMonth;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class DashboardServiceImpl implements DashboardService {

    private final FarmRepository farmRepository;
    private final FieldRepository fieldRepository;
    private final DiagnosisRepository diagnosisRepository;
    private final AlertRepository alertRepository;
    private final WeatherRepository weatherRepository;
    private final FarmMapper farmMapper;
    private final DiagnosisMapper diagnosisMapper;
    private final AlertMapper alertMapper;
    private final WeatherMapper weatherMapper;

    @Override
    @Transactional(readOnly = true)
    public DashboardSummaryResponse summary(String userEmail, Long selectedFarmId) {
        List<Farm> farms = farmRepository.findByUserEmail(userEmail);
        List<Field> fields = fieldRepository.findByFarmUserEmail(userEmail);
        List<Diagnosis> diagnoses = diagnosisRepository.findByFieldFarmUserEmail(userEmail);
        List<Alert> unreadAlerts = alertRepository.findByFarmUserEmailAndIsReadFalseOrderByCreatedAtDesc(userEmail);
        List<Alert> allAlerts = alertRepository.findByFarmUserEmailOrderByCreatedAtDesc(userEmail);

        Long resolvedFarmId = resolveFarmId(farms, selectedFarmId, userEmail);
        WeatherResponse latestWeather = resolvedFarmId == null
                ? null
                : weatherRepository.findFirstByFarmIdOrderByRecordedAtDesc(resolvedFarmId)
                        .map(weatherMapper::toResponse)
                        .orElse(null);

        long healthyCount = diagnoses.stream().filter(this::isHealthyDiagnosis).count();
        long sickCount = diagnoses.size() - healthyCount;

        return DashboardSummaryResponse.builder()
                .farmCount(farms.size())
                .fieldCount(fields.size())
                .totalSurfaceHectares(totalSurface(fields))
                .diagnosisCount(diagnoses.size())
                .healthyDiagnosisCount(healthyCount)
                .sickDiagnosisCount(sickCount)
                .mostFrequentDiseases(mostFrequentDiseases(diagnoses))
                .diagnosesByMonth(diagnosesByMonth(diagnoses))
                .unreadAlertCount(unreadAlerts.size())
                .latestWeather(latestWeather)
                .farms(farms.stream().map(farmMapper::toResponse).toList())
                .selectedFarmId(resolvedFarmId)
                .latestAlerts(allAlerts.stream().limit(5).map(alertMapper::toResponse).toList())
                .latestDiagnoses(diagnoses.stream()
                        .sorted(Comparator.comparing(Diagnosis::getDiagnosedAt).reversed())
                        .limit(5)
                        .map(diagnosisMapper::toResponse)
                        .toList())
                .build();
    }

    private Long resolveFarmId(List<Farm> farms, Long selectedFarmId, String userEmail) {
        if (farms.isEmpty()) {
            return null;
        }

        if (selectedFarmId == null) {
            return farms.getFirst().getId();
        }

        boolean owned = farms.stream().anyMatch(farm -> farm.getId().equals(selectedFarmId));
        if (!owned) {
            throw new AccessDeniedException("Access denied to dashboard farm");
        }

        return selectedFarmId;
    }

    private BigDecimal totalSurface(List<Field> fields) {
        return fields.stream()
                .map(Field::getAreaHectares)
                .filter(value -> value != null)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
    }

    private List<DiseaseStatResponse> mostFrequentDiseases(List<Diagnosis> diagnoses) {
        Map<String, Long> counts = new LinkedHashMap<>();
        diagnoses.stream()
                .filter(diagnosis -> !isHealthyDiagnosis(diagnosis))
                .forEach(diagnosis -> counts.merge(diagnosis.getDiseaseName(), 1L, Long::sum));

        return counts.entrySet().stream()
                .sorted(Map.Entry.<String, Long>comparingByValue().reversed())
                .limit(5)
                .map(entry -> DiseaseStatResponse.builder()
                        .diseaseName(entry.getKey())
                        .count(entry.getValue())
                        .build())
                .toList();
    }

    private List<MonthlyDiagnosisResponse> diagnosesByMonth(List<Diagnosis> diagnoses) {
        Map<YearMonth, Long> counts = new LinkedHashMap<>();
        diagnoses.stream()
                .filter(diagnosis -> diagnosis.getDiagnosedAt() != null)
                .sorted(Comparator.comparing(Diagnosis::getDiagnosedAt))
                .forEach(diagnosis -> counts.merge(YearMonth.from(diagnosis.getDiagnosedAt()), 1L, Long::sum));

        return counts.entrySet().stream()
                .map(entry -> MonthlyDiagnosisResponse.builder()
                        .month(entry.getKey().toString())
                        .count(entry.getValue())
                        .build())
                .toList();
    }

    private boolean isHealthyDiagnosis(Diagnosis diagnosis) {
        String diseaseName = diagnosis.getDiseaseName();
        if (diseaseName == null) {
            return false;
        }

        String normalized = diseaseName.toLowerCase(Locale.ROOT);
        return normalized.contains("healthy")
                || normalized.contains("saine")
                || normalized.contains("sain");
    }
}
