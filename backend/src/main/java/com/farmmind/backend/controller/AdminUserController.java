package com.farmmind.backend.controller;

import com.farmmind.backend.dto.AdminEnabledRequest;
import com.farmmind.backend.dto.AdminRoleRequest;
import com.farmmind.backend.dto.UserResponse;
import com.farmmind.backend.service.AdminUserService;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.responses.ApiResponses;
import jakarta.validation.Valid;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/admin/users")
@RequiredArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
@ApiResponses({
        @ApiResponse(responseCode = "403", description = "Admin role required")
})
public class AdminUserController {

    private final AdminUserService adminUserService;

    @GetMapping
    public List<UserResponse> findAll() {
        return adminUserService.findAll();
    }

    @PatchMapping("/{id}/role")
    public UserResponse updateRole(
            @PathVariable Long id,
            @Valid @RequestBody AdminRoleRequest request
    ) {
        return adminUserService.updateRole(id, request.getRole());
    }

    @PatchMapping("/{id}/enabled")
    public UserResponse updateEnabled(
            @PathVariable Long id,
            @Valid @RequestBody AdminEnabledRequest request
    ) {
        return adminUserService.updateEnabled(id, request.getEnabled());
    }
}
