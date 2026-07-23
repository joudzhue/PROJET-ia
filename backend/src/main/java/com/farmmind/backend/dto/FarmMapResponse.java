package com.farmmind.backend.dto;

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
public class FarmMapResponse {

    private Long id;

    private String name;

    private Double latitude;

    private Double longitude;

    private String location;
}
