package com.farmmind.backend.service;

import com.farmmind.backend.dto.WeatherRequest;
import com.farmmind.backend.dto.WeatherForecastResponse;
import com.farmmind.backend.dto.WeatherResponse;
import java.util.List;

public interface WeatherService {

    WeatherResponse findLatestByFarmId(Long farmId, String userEmail);

    WeatherResponse refresh(Long farmId, WeatherRequest request, String userEmail);

    List<WeatherForecastResponse> forecast(Long farmId, String userEmail);
}
