package com.farmmind.backend.service;

import com.farmmind.backend.dto.DashboardSummaryResponse;

public interface DashboardService {

    DashboardSummaryResponse summary(String userEmail, Long selectedFarmId);
}
