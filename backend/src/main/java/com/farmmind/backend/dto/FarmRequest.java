package com.farmmind.backend.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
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
public class FarmRequest {

    @NotBlank
    @Size(max = 150)
    private String name;

    @Size(max = 180)
    private String location;

    private Double latitude;

    private Double longitude;
}
