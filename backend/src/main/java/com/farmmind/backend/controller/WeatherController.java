package com.farmmind.backend.controller;

import com.farmmind.backend.dto.WeatherForecastResponse;
import com.farmmind.backend.dto.WeatherRequest;
import com.farmmind.backend.dto.WeatherResponse;
import com.farmmind.backend.service.WeatherService;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import jakarta.validation.Valid;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequiredArgsConstructor
@ApiResponses({
        @ApiResponse(responseCode = "403", description = "Access denied: resource belongs to another user")
})
public class WeatherController {

    private final WeatherService weatherService;

    @GetMapping("/api/farms/{farmId}/weather")
    public ResponseEntity<WeatherResponse> findLatestByFarmId(
            @PathVariable Long farmId,
            Authentication authentication
    ) {
        return ResponseEntity.ok(weatherService.findLatestByFarmId(farmId, authentication.getName()));
    }

    @GetMapping("/api/farms/{farmId}/weather/forecast")
    public ResponseEntity<List<WeatherForecastResponse>> forecast(
            @PathVariable Long farmId,
            Authentication authentication
    ) {
        return ResponseEntity.ok(weatherService.forecast(farmId, authentication.getName()));
    }

    @PostMapping("/api/farms/{farmId}/weather/refresh")
    public ResponseEntity<WeatherResponse> refresh(
            @PathVariable Long farmId,
            @Valid @RequestBody(required = false) WeatherRequest request,
            Authentication authentication
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(weatherService.refresh(farmId, request, authentication.getName()));
    }
}
