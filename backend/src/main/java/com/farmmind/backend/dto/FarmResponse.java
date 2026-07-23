package com.farmmind.backend.dto;

import java.time.LocalDateTime;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class FarmResponse {

    private Long id;
    private String name;
    private String location;
    private Double latitude;
    private Double longitude;
    private LocalDateTime createdAt;
    private Long userId;
    private String ownerEmail;
    private Long advisorId;
    private String advisorEmail;
}
