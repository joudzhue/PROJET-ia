package com.farmmind.backend.service;

import com.farmmind.backend.dto.FieldRequest;
import com.farmmind.backend.dto.FieldResponse;
import java.util.List;

public interface FieldService {

    List<FieldResponse> findAll(String userEmail);

    FieldResponse findById(Long id, String userEmail);

    List<FieldResponse> findByFarmId(Long farmId, String userEmail);

    FieldResponse create(Long farmId, FieldRequest request, String userEmail);

    FieldResponse update(Long id, FieldRequest request, String userEmail);

    void delete(Long id, String userEmail);
}
