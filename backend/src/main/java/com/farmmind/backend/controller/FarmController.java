package com.farmmind.backend.controller;

import com.farmmind.backend.dto.FarmRequest;
import com.farmmind.backend.dto.FarmMapResponse;
import com.farmmind.backend.dto.FarmResponse;
import com.farmmind.backend.service.FarmService;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import jakarta.validation.Valid;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/farms")
@RequiredArgsConstructor
@ApiResponses({
        @ApiResponse(responseCode = "403", description = "Access denied: resource belongs to another user")
})
public class FarmController {

    private final FarmService farmService;

    @GetMapping
    public ResponseEntity<List<FarmResponse>> findAll(Authentication authentication) {
        return ResponseEntity.ok(farmService.findAll(authentication.getName()));
    }

    @GetMapping("/map")
    public ResponseEntity<List<FarmMapResponse>> findAllForMap(Authentication authentication) {
        return ResponseEntity.ok(farmService.findAllForMap(authentication.getName()));
    }

    @GetMapping("/{id}")
    public ResponseEntity<FarmResponse> findById(
            @PathVariable Long id,
            Authentication authentication
    ) {
        return ResponseEntity.ok(farmService.findById(id, authentication.getName()));
    }

    @PostMapping
    public ResponseEntity<FarmResponse> create(
            @Valid @RequestBody FarmRequest request,
            Authentication authentication
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(farmService.create(request, authentication.getName()));
    }

    @PutMapping("/{id}")
    public ResponseEntity<FarmResponse> update(
            @PathVariable Long id,
            @Valid @RequestBody FarmRequest request,
            Authentication authentication
    ) {
        return ResponseEntity.ok(farmService.update(id, request, authentication.getName()));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(
            @PathVariable Long id,
            Authentication authentication
    ) {
        farmService.delete(id, authentication.getName());
        return ResponseEntity.noContent().build();
    }
}
