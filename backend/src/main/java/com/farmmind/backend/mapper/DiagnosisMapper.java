package com.farmmind.backend.mapper;

import com.farmmind.backend.dto.DiagnosisRequest;
import com.farmmind.backend.dto.DiagnosisResponse;
import com.farmmind.backend.dto.AiDiagnosisResponse;
import com.farmmind.backend.entity.Diagnosis;
import com.farmmind.backend.entity.Field;
import java.time.LocalDateTime;
import org.springframework.stereotype.Component;

@Component
public class DiagnosisMapper {

    public Diagnosis toEntity(DiagnosisRequest request, Field field) {
        return Diagnosis.builder()
                .imageUrl(request.getImageUrl())
                .diseaseName(request.getDiseaseName())
                .confidence(request.getConfidence())
                .description(request.getDescription())
                .treatment(request.getTreatment())
                .diagnosedAt(LocalDateTime.now())
                .field(field)
                .build();
    }

    public Diagnosis toEntity(AiDiagnosisResponse response, Field field, String imageUrl) {
        return Diagnosis.builder()
                .imageUrl(imageUrl)
                .diseaseName(response.getDiseaseName())
                .confidence(response.getConfidence())
                .description(response.getDescription())
                .treatment(response.getTreatment())
                .diagnosedAt(LocalDateTime.now())
                .field(field)
                .build();
    }

    public DiagnosisResponse toResponse(Diagnosis diagnosis) {
        return DiagnosisResponse.builder()
                .id(diagnosis.getId())
                .imageUrl(diagnosis.getImageUrl())
                .diseaseName(diagnosis.getDiseaseName())
                .confidence(diagnosis.getConfidence())
                .description(diagnosis.getDescription())
                .treatment(diagnosis.getTreatment())
                .diagnosedAt(diagnosis.getDiagnosedAt())
                .fieldId(diagnosis.getField().getId())
                .fieldName(diagnosis.getField().getName())
                .build();
    }
}
