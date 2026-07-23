package com.farmmind.backend.mapper;

import com.farmmind.backend.dto.FieldRequest;
import com.farmmind.backend.dto.FieldResponse;
import com.farmmind.backend.entity.Farm;
import com.farmmind.backend.entity.Field;
import java.time.LocalDateTime;
import org.springframework.stereotype.Component;

@Component
public class FieldMapper {

    public Field toEntity(FieldRequest request, Farm farm) {
        return Field.builder()
                .name(request.getName())
                .areaHectares(request.getAreaHectares())
                .cropType(request.getCropType())
                .createdAt(LocalDateTime.now())
                .farm(farm)
                .build();
    }

    public FieldResponse toResponse(Field field) {
        return FieldResponse.builder()
                .id(field.getId())
                .name(field.getName())
                .areaHectares(field.getAreaHectares())
                .cropType(field.getCropType())
                .createdAt(field.getCreatedAt())
                .farmId(field.getFarm().getId())
                .farmName(field.getFarm().getName())
                .build();
    }

    public void updateEntity(Field field, FieldRequest request) {
        field.setName(request.getName());
        field.setAreaHectares(request.getAreaHectares());
        field.setCropType(request.getCropType());
    }
}
