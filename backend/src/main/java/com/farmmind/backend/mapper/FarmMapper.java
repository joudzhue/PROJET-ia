package com.farmmind.backend.mapper;

import com.farmmind.backend.dto.FarmRequest;
import com.farmmind.backend.dto.FarmMapResponse;
import com.farmmind.backend.dto.FarmResponse;
import com.farmmind.backend.entity.Farm;
import com.farmmind.backend.entity.User;
import java.time.LocalDateTime;
import org.springframework.stereotype.Component;

@Component
public class FarmMapper {

    public Farm toEntity(FarmRequest request, User user) {
        return Farm.builder()
                .name(request.getName())
                .location(request.getLocation())
                .latitude(request.getLatitude())
                .longitude(request.getLongitude())
                .createdAt(LocalDateTime.now())
                .user(user)
                .build();
    }

    public FarmResponse toResponse(Farm farm) {
        return FarmResponse.builder()
                .id(farm.getId())
                .name(farm.getName())
                .location(farm.getLocation())
                .latitude(farm.getLatitude())
                .longitude(farm.getLongitude())
                .createdAt(farm.getCreatedAt())
                .userId(farm.getUser().getId())
                .ownerEmail(farm.getUser().getEmail())
                .advisorId(farm.getAdvisor() == null ? null : farm.getAdvisor().getId())
                .advisorEmail(farm.getAdvisor() == null ? null : farm.getAdvisor().getEmail())
                .build();
    }

    public FarmMapResponse toMapResponse(Farm farm) {
        return FarmMapResponse.builder()
                .id(farm.getId())
                .name(farm.getName())
                .latitude(farm.getLatitude())
                .longitude(farm.getLongitude())
                .location(farm.getLocation())
                .build();
    }

    public void updateEntity(Farm farm, FarmRequest request) {
        farm.setName(request.getName());
        farm.setLocation(request.getLocation());
        farm.setLatitude(request.getLatitude());
        farm.setLongitude(request.getLongitude());
    }
}
