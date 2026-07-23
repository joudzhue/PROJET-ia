package com.farmmind.backend.controller;

import com.farmmind.backend.dto.FieldRequest;
import com.farmmind.backend.dto.FieldResponse;
import com.farmmind.backend.service.FieldService;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import jakarta.validation.Valid;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequiredArgsConstructor
@ApiResponses({
        @ApiResponse(responseCode = "403", description = "Access denied: resource belongs to another user")
})
public class FieldController {

    private final FieldService fieldService;

    @GetMapping("/api/fields")
    public ResponseEntity<List<FieldResponse>> findAll(Authentication authentication) {
        return ResponseEntity.ok(fieldService.findAll(authentication.getName()));
    }

    @GetMapping("/api/fields/{id}")
    public ResponseEntity<FieldResponse> findById(
            @PathVariable Long id,
            Authentication authentication
    ) {
        return ResponseEntity.ok(fieldService.findById(id, authentication.getName()));
    }

    @GetMapping("/api/farms/{farmId}/fields")
    public ResponseEntity<List<FieldResponse>> findByFarmId(
            @PathVariable Long farmId,
            Authentication authentication
    ) {
        return ResponseEntity.ok(fieldService.findByFarmId(farmId, authentication.getName()));
    }

    @PostMapping("/api/farms/{farmId}/fields")
    public ResponseEntity<FieldResponse> create(
            @PathVariable Long farmId,
            @Valid @RequestBody FieldRequest request,
            Authentication authentication
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(fieldService.create(farmId, request, authentication.getName()));
    }

    @PutMapping("/api/fields/{id}")
    public ResponseEntity<FieldResponse> update(
            @PathVariable Long id,
            @Valid @RequestBody FieldRequest request,
            Authentication authentication
    ) {
        return ResponseEntity.ok(fieldService.update(id, request, authentication.getName()));
    }

    @DeleteMapping("/api/fields/{id}")
    public ResponseEntity<Void> delete(
            @PathVariable Long id,
            Authentication authentication
    ) {
        fieldService.delete(id, authentication.getName());
        return ResponseEntity.noContent().build();
    }
}
