package com.farmmind.backend.repository;

import com.farmmind.backend.entity.Alert;
import java.time.LocalDateTime;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface AlertRepository extends JpaRepository<Alert, Long> {

    List<Alert> findByFarmUserEmailOrderByCreatedAtDesc(String email);

    List<Alert> findByFarmUserEmailAndIsReadFalseOrderByCreatedAtDesc(String email);

    @Query("""
            select case when count(alert) > 0 then true else false end
            from Alert alert
            where alert.farm.id = :farmId
              and ((:fieldId is null and alert.field is null) or alert.field.id = :fieldId)
              and ((:diagnosisId is null and alert.diagnosis is null) or alert.diagnosis.id = :diagnosisId)
              and alert.type = :type
              and alert.title = :title
              and alert.createdAt > :createdAfter
            """)
    boolean existsDuplicate(
            @Param("farmId") Long farmId,
            @Param("fieldId") Long fieldId,
            @Param("diagnosisId") Long diagnosisId,
            @Param("type") String type,
            @Param("title") String title,
            @Param("createdAfter") LocalDateTime createdAfter
    );
}
