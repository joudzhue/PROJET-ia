package com.farmmind.backend.service;

import com.farmmind.backend.dto.FarmRequest;
import com.farmmind.backend.dto.FarmMapResponse;
import com.farmmind.backend.dto.FarmResponse;
import java.util.List;

public interface FarmService {

    List<FarmResponse> findAll(String userEmail);

    List<FarmMapResponse> findAllForMap(String userEmail);

    FarmResponse findById(Long id, String userEmail);

    FarmResponse create(FarmRequest request, String userEmail);

    FarmResponse update(Long id, FarmRequest request, String userEmail);

    void delete(Long id, String userEmail);
}
