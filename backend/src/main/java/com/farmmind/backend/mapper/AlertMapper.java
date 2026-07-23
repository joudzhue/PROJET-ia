package com.farmmind.backend.mapper;

import com.farmmind.backend.dto.AlertResponse;
import com.farmmind.backend.entity.Alert;
import com.farmmind.backend.entity.Field;
import org.springframework.stereotype.Component;

@Component
public class AlertMapper {

    public AlertResponse toResponse(Alert alert) {
        Field field = alert.getField();
        return AlertResponse.builder()
                .id(alert.getId())
                .type(alert.getType())
                .severity(alert.getSeverity())
                .title(alert.getTitle())
                .message(alert.getMessage())
                .isRead(alert.isRead())
                .createdAt(alert.getCreatedAt())
                .farmId(alert.getFarm().getId())
                .farmName(alert.getFarm().getName())
                .fieldId(field == null ? null : field.getId())
                .fieldName(field == null ? null : field.getName())
                .diagnosisId(alert.getDiagnosis() == null ? null : alert.getDiagnosis().getId())
                .build();
    }
}
