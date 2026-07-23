package com.farmmind.backend.controller;

import com.farmmind.backend.dto.DashboardSummaryResponse;
import com.farmmind.backend.service.DashboardService;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequiredArgsConstructor
@ApiResponses({
        @ApiResponse(responseCode = "403", description = "Access denied: resource belongs to another user")
})
public class DashboardController {

    private final DashboardService dashboardService;

    @GetMapping("/api/dashboard/summary")
    public ResponseEntity<DashboardSummaryResponse> summary(
            @RequestParam(required = false) Long farmId,
            Authentication authentication
    ) {
        return ResponseEntity.ok(dashboardService.summary(authentication.getName(), farmId));
    }
}
