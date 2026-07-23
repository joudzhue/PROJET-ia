package com.farmmind.backend.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.farmmind.backend.dto.AuthRequest;
import com.farmmind.backend.dto.AuthResponse;
import com.farmmind.backend.dto.RegisterRequest;
import com.farmmind.backend.entity.Role;
import com.farmmind.backend.repository.UserRepository;
import com.farmmind.backend.security.JwtService;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.crypto.password.PasswordEncoder;

class AuthServiceTest {

    private static final String EMAIL = "owner@farmmind.test";
    private static final String PASSWORD = "password123";
    private static final UserDetails USER_DETAILS = User.withUsername(EMAIL)
            .password("encoded")
            .roles("USER")
            .build();

    private final UserRepository userRepository = mock(UserRepository.class);
    private final PasswordEncoder passwordEncoder = mock(PasswordEncoder.class);
    private final AuthenticationManager authenticationManager = mock(AuthenticationManager.class);
    private final UserDetailsService userDetailsService = mock(UserDetailsService.class);
    private final JwtService jwtService = mock(JwtService.class);
    private final AuthService authService = new AuthService(
            userRepository,
            passwordEncoder,
            authenticationManager,
            userDetailsService,
            jwtService
    );

    @Test
    void registerCreatesUserAndReturnsJwt() {
        when(userRepository.existsByEmail(EMAIL)).thenReturn(false);
        when(passwordEncoder.encode(PASSWORD)).thenReturn("encoded");
        when(userDetailsService.loadUserByUsername(EMAIL)).thenReturn(USER_DETAILS);
        when(jwtService.generateToken(USER_DETAILS)).thenReturn("jwt-token");

        AuthResponse response = authService.register(registerRequest());

        assertThat(response.getToken()).isEqualTo("jwt-token");
        assertThat(response.getTokenType()).isEqualTo("Bearer");
        ArgumentCaptor<com.farmmind.backend.entity.User> captor =
                ArgumentCaptor.forClass(com.farmmind.backend.entity.User.class);
        verify(userRepository).save(captor.capture());
        assertThat(captor.getValue().getRole()).isEqualTo(Role.FARMER);
        assertThat(captor.getValue().isEnabled()).isTrue();
    }

    @Test
    void registerRejectsExistingEmail() {
        when(userRepository.existsByEmail(EMAIL)).thenReturn(true);

        assertThatThrownBy(() -> authService.register(registerRequest()))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("Email already exists");
    }

    @Test
    void loginReturnsJwt() {
        when(userDetailsService.loadUserByUsername(EMAIL)).thenReturn(USER_DETAILS);
        when(jwtService.generateToken(USER_DETAILS)).thenReturn("login-token");

        AuthResponse response = authService.login(authRequest());

        assertThat(response.getToken()).isEqualTo("login-token");
        verify(authenticationManager).authenticate(any());
    }

    @Test
    void loginRejectsBadPassword() {
        when(authenticationManager.authenticate(any()))
                .thenThrow(new BadCredentialsException("bad credentials"));

        assertThatThrownBy(() -> authService.login(authRequest()))
                .isInstanceOf(BadCredentialsException.class);
    }

    private static RegisterRequest registerRequest() {
        return RegisterRequest.builder()
                .firstName("Farm")
                .lastName("Owner")
                .email(EMAIL)
                .password(PASSWORD)
                .build();
    }

    private static AuthRequest authRequest() {
        return AuthRequest.builder()
                .email(EMAIL)
                .password(PASSWORD)
                .build();
    }
}
