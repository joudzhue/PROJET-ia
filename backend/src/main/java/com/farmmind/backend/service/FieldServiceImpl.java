package com.farmmind.backend.service;

import com.farmmind.backend.dto.FieldRequest;
import com.farmmind.backend.dto.FieldResponse;
import com.farmmind.backend.entity.Farm;
import com.farmmind.backend.entity.Field;
import com.farmmind.backend.exception.AccessDeniedException;
import com.farmmind.backend.exception.ResourceNotFoundException;
import com.farmmind.backend.mapper.FieldMapper;
import com.farmmind.backend.repository.FarmRepository;
import com.farmmind.backend.repository.FieldRepository;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class FieldServiceImpl implements FieldService {

    private final FieldRepository fieldRepository;
    private final FarmRepository farmRepository;
    private final FieldMapper fieldMapper;

    @Override
    @Transactional(readOnly = true)
    public List<FieldResponse> findAll(String userEmail) {
        return fieldRepository.findByFarmUserEmail(userEmail)
                .stream()
                .map(fieldMapper::toResponse)
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public FieldResponse findById(Long id, String userEmail) {
        return fieldMapper.toResponse(findOwnedFieldById(id, userEmail));
    }

    @Override
    @Transactional(readOnly = true)
    public List<FieldResponse> findByFarmId(Long farmId, String userEmail) {
        findOwnedFarmById(farmId, userEmail);
        return fieldRepository.findByFarmIdAndFarmUserEmail(farmId, userEmail)
                .stream()
                .map(fieldMapper::toResponse)
                .toList();
    }

    @Override
    @Transactional
    public FieldResponse create(Long farmId, FieldRequest request, String userEmail) {
        Farm farm = findOwnedFarmById(farmId, userEmail);
        Field field = fieldMapper.toEntity(request, farm);
        return fieldMapper.toResponse(fieldRepository.save(field));
    }

    @Override
    @Transactional
    public FieldResponse update(Long id, FieldRequest request, String userEmail) {
        Field field = findOwnedFieldById(id, userEmail);
        fieldMapper.updateEntity(field, request);
        return fieldMapper.toResponse(fieldRepository.save(field));
    }

    @Override
    @Transactional
    public void delete(Long id, String userEmail) {
        Field field = findOwnedFieldById(id, userEmail);
        fieldRepository.delete(field);
    }

    private Field findFieldById(Long id) {
        return fieldRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Field not found"));
    }

    private Farm findFarmById(Long id) {
        return farmRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Farm not found"));
    }

    private Farm findOwnedFarmById(Long id, String userEmail) {
        Farm farm = findFarmById(id);
        if (!farm.getUser().getEmail().equals(userEmail)) {
            throw new AccessDeniedException("Access denied to farm");
        }
        return farm;
    }

    private Field findOwnedFieldById(Long id, String userEmail) {
        Field field = findFieldById(id);
        if (!field.getFarm().getUser().getEmail().equals(userEmail)) {
            throw new AccessDeniedException("Access denied to field");
        }
        return field;
    }
}
