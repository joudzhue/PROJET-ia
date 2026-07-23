package com.farmmind.backend.repository;

import com.farmmind.backend.entity.Weather;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;

public interface WeatherRepository extends JpaRepository<Weather, Long> {

    Optional<Weather> findFirstByFarmIdOrderByRecordedAtDesc(Long farmId);
}
