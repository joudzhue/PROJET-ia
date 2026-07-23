package com.farmmind.backend.service;

import com.farmmind.backend.dto.AlertResponse;
import com.farmmind.backend.entity.Diagnosis;
import com.farmmind.backend.entity.Weather;
import java.util.List;

public interface AlertService {

    List<AlertResponse> findAll(String userEmail);

    List<AlertResponse> findUnread(String userEmail);

    AlertResponse markAsRead(Long id, String userEmail);

    void markAllAsRead(String userEmail);

    void delete(Long id, String userEmail);

    void evaluateWeather(Weather weather);

    void evaluateDiagnosis(Diagnosis diagnosis);
}
