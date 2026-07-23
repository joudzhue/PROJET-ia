package com.farmmind.backend.dto;

import java.math.BigDecimal;
import java.util.List;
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
public class DashboardSummaryResponse {

    private long farmCount;

    private long fieldCount;

    private BigDecimal totalSurfaceHectares;

    private long diagnosisCount;

    private long healthyDiagnosisCount;

    private long sickDiagnosisCount;

    private List<DiseaseStatResponse> mostFrequentDiseases;

    private List<MonthlyDiagnosisResponse> diagnosesByMonth;

    private long unreadAlertCount;

    private WeatherResponse latestWeather;

    private List<FarmResponse> farms;

    private Long selectedFarmId;

    private List<AlertResponse> latestAlerts;

    private List<DiagnosisResponse> latestDiagnoses;
}
