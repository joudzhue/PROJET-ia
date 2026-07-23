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
public class AlertResponse {

    private Long id;

    private String type;

    private String severity;

    private String title;

    private String message;

    private boolean isRead;

    private LocalDateTime createdAt;

    private Long farmId;

    private String farmName;

    private Long fieldId;

    private String fieldName;

    private Long diagnosisId;
}
