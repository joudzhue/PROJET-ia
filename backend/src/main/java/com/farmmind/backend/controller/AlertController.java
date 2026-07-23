package com.farmmind.backend.controller;

import com.farmmind.backend.dto.AlertResponse;
import com.farmmind.backend.service.AlertService;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/alerts")
@RequiredArgsConstructor
@ApiResponses({
        @ApiResponse(responseCode = "403", description = "Access denied: resource belongs to another user")
})
public class AlertController {

    private final AlertService alertService;

    @GetMapping
    public ResponseEntity<List<AlertResponse>> findAll(Authentication authentication) {
        return ResponseEntity.ok(alertService.findAll(authentication.getName()));
    }

    @GetMapping("/unread")
    public ResponseEntity<List<AlertResponse>> findUnread(Authentication authentication) {
        return ResponseEntity.ok(alertService.findUnread(authentication.getName()));
    }

    @PatchMapping("/{id}/read")
    public ResponseEntity<AlertResponse> markAsRead(
            @PathVariable Long id,
            Authentication authentication
    ) {
        return ResponseEntity.ok(alertService.markAsRead(id, authentication.getName()));
    }

    @PatchMapping("/read-all")
    public ResponseEntity<Void> markAllAsRead(Authentication authentication) {
        alertService.markAllAsRead(authentication.getName());
        return ResponseEntity.noContent().build();
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(
            @PathVariable Long id,
            Authentication authentication
    ) {
        alertService.delete(id, authentication.getName());
        return ResponseEntity.noContent().build();
    }
}
