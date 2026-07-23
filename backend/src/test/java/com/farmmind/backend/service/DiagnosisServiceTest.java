package com.farmmind.backend.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.farmmind.backend.dto.DiagnosisResponse;
import com.farmmind.backend.entity.Diagnosis;
import com.farmmind.backend.entity.Field;
import com.farmmind.backend.exception.AccessDeniedException;
import com.farmmind.backend.exception.AiServiceUnavailableException;
import com.farmmind.backend.mapper.DiagnosisMapper;
import com.farmmind.backend.repository.DiagnosisRepository;
import com.farmmind.backend.repository.FieldRepository;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockMultipartFile;

class DiagnosisServiceTest {

    private static final String USER_EMAIL = "owner@farmmind.test";
    private static final String OTHER_EMAIL = "other@farmmind.test";

    private final DiagnosisRepository diagnosisRepository = mock(DiagnosisRepository.class);
    private final FieldRepository fieldRepository = mock(FieldRepository.class);
    private final AiDiagnosisClient aiDiagnosisClient = mock(AiDiagnosisClient.class);
    private final AlertService alertService = mock(AlertService.class);
    private final DiagnosisService diagnosisService = new DiagnosisServiceImpl(
            diagnosisRepository,
            fieldRepository,
            new DiagnosisMapper(),
            aiDiagnosisClient,
            mock(DiagnosisImageStorageService.class),
            alertService
    );

    @Test
    void historyReturnsOnlyConnectedUsersDiagnoses() {
        Diagnosis diagnosis = diagnosis(30L, USER_EMAIL);
        when(diagnosisRepository.findByFieldFarmUserEmail(USER_EMAIL)).thenReturn(List.of(diagnosis));

        List<DiagnosisResponse> history = diagnosisService.findAll(USER_EMAIL);

        assertThat(history).hasSize(1);
        assertThat(history.getFirst().getDiseaseName()).isEqualTo("Healthy");
    }

    @Test
    void deleteOwnedDiagnosis() {
        Diagnosis diagnosis = diagnosis(30L, USER_EMAIL);
        when(diagnosisRepository.findById(30L)).thenReturn(Optional.of(diagnosis));

        diagnosisService.delete(30L, USER_EMAIL);

        verify(diagnosisRepository).delete(diagnosis);
    }

    @Test
    void rejectsAnotherUsersDiagnosis() {
        when(diagnosisRepository.findById(30L)).thenReturn(Optional.of(diagnosis(30L, OTHER_EMAIL)));

        assertThatThrownBy(() -> diagnosisService.delete(30L, USER_EMAIL))
                .isInstanceOf(AccessDeniedException.class);
    }

    @Test
    void propagatesUnavailableAiService() {
        Field field = FieldServiceTest.field(20L, USER_EMAIL, "Field");
        when(fieldRepository.findById(20L)).thenReturn(Optional.of(field));
        MockMultipartFile image = new MockMultipartFile("image", "leaf.jpg", "image/jpeg", "fake".getBytes());
        when(aiDiagnosisClient.analyze(image))
                .thenThrow(new AiServiceUnavailableException("AI unavailable"));

        assertThatThrownBy(() -> diagnosisService.analyze(20L, image, USER_EMAIL))
                .isInstanceOf(AiServiceUnavailableException.class);
    }

    private static Diagnosis diagnosis(Long id, String ownerEmail) {
        return Diagnosis.builder()
                .id(id)
                .diseaseName("Healthy")
                .confidence(BigDecimal.valueOf(91.5))
                .description("Ok")
                .treatment("None")
                .diagnosedAt(LocalDateTime.now())
                .field(FieldServiceTest.field(20L, ownerEmail, "Field"))
                .build();
    }
}
