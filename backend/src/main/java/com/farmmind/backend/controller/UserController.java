package com.farmmind.backend.controller;

import com.farmmind.backend.dto.PasswordChangeRequest;
import com.farmmind.backend.dto.UserResponse;
import com.farmmind.backend.dto.UserUpdateRequest;
import com.farmmind.backend.service.UserService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/users")
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;

    @GetMapping("/me")
    public UserResponse me(Authentication authentication) {
        return userService.me(authentication.getName());
    }

    @PutMapping("/me")
    public UserResponse updateMe(
            Authentication authentication,
            @Valid @RequestBody UserUpdateRequest request
    ) {
        return userService.updateMe(authentication.getName(), request);
    }

    @PutMapping("/me/password")
    public void changePassword(
            Authentication authentication,
            @Valid @RequestBody PasswordChangeRequest request
    ) {
        userService.changePassword(authentication.getName(), request);
    }
}
