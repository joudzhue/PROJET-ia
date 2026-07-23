package com.farmmind.backend.repository;

import com.farmmind.backend.entity.Field;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface FieldRepository extends JpaRepository<Field, Long> {

    List<Field> findByFarmId(Long farmId);

    List<Field> findByFarmUserEmail(String email);

    List<Field> findByFarmIdAndFarmUserEmail(Long farmId, String email);
}
