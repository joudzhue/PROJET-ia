package com.farmmind.backend.controller;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.farmmind.backend.dto.FarmResponse;
import com.farmmind.backend.service.FarmService;
import java.time.LocalDateTime;
import java.util.List;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

class FarmControllerTest {

    private static final String USER_EMAIL = "owner@farmmind.test";

    private final FarmService farmService = mock(FarmService.class);
    private final ObjectMapper objectMapper = new ObjectMapper();
    private MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        mockMvc = MockMvcBuilders.standaloneSetup(new FarmController(farmService)).build();
    }

    @Test
    void findAllUsesConnectedUser() throws Exception {
        when(farmService.findAll(USER_EMAIL)).thenReturn(List.of(farmResponse()));

        mockMvc.perform(get("/api/farms").principal(principal()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].ownerEmail").value(USER_EMAIL));
    }

    @Test
    void createUsesConnectedUser() throws Exception {
        when(farmService.create(any(), eq(USER_EMAIL))).thenReturn(farmResponse());

        mockMvc.perform(post("/api/farms")
                        .principal(principal())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(java.util.Map.of(
                                "name", "Farm",
                                "location", "Rabat",
                                "latitude", 34.0209,
                                "longitude", -6.8416
                        ))))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.name").value("Farm"));

        verify(farmService).create(any(), eq(USER_EMAIL));
    }

    private static FarmResponse farmResponse() {
        return FarmResponse.builder()
                .id(1L)
                .name("Farm")
                .location("Rabat")
                .latitude(34.0209)
                .longitude(-6.8416)
                .createdAt(LocalDateTime.now())
                .userId(1L)
                .ownerEmail(USER_EMAIL)
                .build();
    }

    private static Authentication principal() {
        return new UsernamePasswordAuthenticationToken(USER_EMAIL, null);
    }
}
