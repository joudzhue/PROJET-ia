package com.farmmind.backend.service;

import com.farmmind.backend.dto.AiDiagnosisResponse;
import com.farmmind.backend.dto.DiagnosisRequest;
import com.farmmind.backend.dto.DiagnosisResponse;
import com.farmmind.backend.entity.Diagnosis;
import com.farmmind.backend.entity.Field;
import com.farmmind.backend.exception.AccessDeniedException;
import com.farmmind.backend.exception.ResourceNotFoundException;
import com.farmmind.backend.mapper.DiagnosisMapper;
import com.farmmind.backend.repository.DiagnosisRepository;
import com.farmmind.backend.repository.FieldRepository;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class DiagnosisServiceImpl implements DiagnosisService {

    private final DiagnosisRepository diagnosisRepository;
    private final FieldRepository fieldRepository;
    private final DiagnosisMapper diagnosisMapper;
    private final AiDiagnosisClient aiDiagnosisClient;
    private final DiagnosisImageStorageService diagnosisImageStorageService;
    private final AlertService alertService;

    @Override
    @Transactional(readOnly = true)
    public List<DiagnosisResponse> findAll(String userEmail) {
        return diagnosisRepository.findByFieldFarmUserEmail(userEmail)
                .stream()
                .map(diagnosisMapper::toResponse)
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public DiagnosisResponse findById(Long id, String userEmail) {
        return diagnosisMapper.toResponse(findOwnedDiagnosisById(id, userEmail));
    }

    @Override
    @Transactional(readOnly = true)
    public List<DiagnosisResponse> findByFieldId(Long fieldId, String userEmail) {
        findOwnedFieldById(fieldId, userEmail);
        return diagnosisRepository.findByFieldIdAndFieldFarmUserEmail(fieldId, userEmail)
                .stream()
                .map(diagnosisMapper::toResponse)
                .toList();
    }

    @Override
    @Transactional
    public DiagnosisResponse create(Long fieldId, DiagnosisRequest request, String userEmail) {
        Field field = findOwnedFieldById(fieldId, userEmail);
        Diagnosis diagnosis = diagnosisMapper.toEntity(request, field);
        Diagnosis savedDiagnosis = diagnosisRepository.save(diagnosis);
        alertService.evaluateDiagnosis(savedDiagnosis);
        return diagnosisMapper.toResponse(savedDiagnosis);
    }

    @Override
    @Transactional
    public DiagnosisResponse analyze(Long fieldId, org.springframework.web.multipart.MultipartFile image, String userEmail) {
        Field field = findOwnedFieldById(fieldId, userEmail);
        AiDiagnosisResponse aiResponse = aiDiagnosisClient.analyze(image);
        String imageUrl = diagnosisImageStorageService.store(image);
        Diagnosis diagnosis = diagnosisMapper.toEntity(
                aiResponse,
                field,
                imageUrl
        );
        Diagnosis savedDiagnosis = diagnosisRepository.save(diagnosis);
        alertService.evaluateDiagnosis(savedDiagnosis);
        return diagnosisMapper.toResponse(savedDiagnosis);
    }

    @Override
    @Transactional
    public void delete(Long id, String userEmail) {
        Diagnosis diagnosis = findOwnedDiagnosisById(id, userEmail);
        diagnosisRepository.delete(diagnosis);
    }

    private Diagnosis findDiagnosisById(Long id) {
        return diagnosisRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Diagnosis not found"));
    }

    private Field findFieldById(Long id) {
        return fieldRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Field not found"));
    }

    private Field findOwnedFieldById(Long id, String userEmail) {
        Field field = findFieldById(id);
        if (!field.getFarm().getUser().getEmail().equals(userEmail)) {
            throw new AccessDeniedException("Access denied to field");
        }
        return field;
    }

    private Diagnosis findOwnedDiagnosisById(Long id, String userEmail) {
        Diagnosis diagnosis = findDiagnosisById(id);
        if (!diagnosis.getField().getFarm().getUser().getEmail().equals(userEmail)) {
            throw new AccessDeniedException("Access denied to diagnosis");
        }
        return diagnosis;
    }
}
