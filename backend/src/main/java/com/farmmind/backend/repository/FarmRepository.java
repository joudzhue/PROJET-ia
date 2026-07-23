package com.farmmind.backend.repository;

import com.farmmind.backend.entity.Farm;
import java.util.List;
import org.springframework.data.jpa.repository.JpaRepository;

public interface FarmRepository extends JpaRepository<Farm, Long> {

    List<Farm> findByUserEmail(String email);

    List<Farm> findByAdvisorEmail(String email);
}
