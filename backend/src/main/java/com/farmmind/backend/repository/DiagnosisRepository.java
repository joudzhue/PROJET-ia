package com.farmmind.backend.repository;

import com.farmmind.backend.entity.Diagnosis;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DiagnosisRepository extends JpaRepository<Diagnosis, Long> {

    List<Diagnosis> findByFieldId(Long fieldId);

    List<Diagnosis> findByFieldFarmUserEmail(String email);

    List<Diagnosis> findByFieldIdAndFieldFarmUserEmail(Long fieldId, String email);
}
