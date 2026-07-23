package com.farmmind.backend.service;

import com.farmmind.backend.dto.DiagnosisRequest;
import com.farmmind.backend.dto.DiagnosisResponse;
import java.util.List;
import org.springframework.web.multipart.MultipartFile;

public interface DiagnosisService {

    List<DiagnosisResponse> findAll(String userEmail);

    DiagnosisResponse findById(Long id, String userEmail);

    List<DiagnosisResponse> findByFieldId(Long fieldId, String userEmail);

    DiagnosisResponse create(Long fieldId, DiagnosisRequest request, String userEmail);

    DiagnosisResponse analyze(Long fieldId, MultipartFile image, String userEmail);

    void delete(Long id, String userEmail);
}
