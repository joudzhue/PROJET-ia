package com.farmmind.backend.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.farmmind.backend.dto.FieldRequest;
import com.farmmind.backend.dto.FieldResponse;
import com.farmmind.backend.entity.Farm;
import com.farmmind.backend.entity.Field;
import com.farmmind.backend.exception.AccessDeniedException;
import com.farmmind.backend.mapper.FieldMapper;
import com.farmmind.backend.repository.FarmRepository;
import com.farmmind.backend.repository.FieldRepository;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class FieldServiceTest {

    private static final String USER_EMAIL = "owner@farmmind.test";
    private static final String OTHER_EMAIL = "other@farmmind.test";

    private final FieldRepository fieldRepository = mock(FieldRepository.class);
    private final FarmRepository farmRepository = mock(FarmRepository.class);
    private final FieldService fieldService = new FieldServiceImpl(
            fieldRepository,
            farmRepository,
            new FieldMapper()
    );

    @Test
    void createFieldOnOwnedFarm() {
        Farm farm = FarmServiceTest.farm(1L, USER_EMAIL, "Farm");
        when(farmRepository.findById(1L)).thenReturn(Optional.of(farm));
        when(fieldRepository.save(org.mockito.ArgumentMatchers.any(Field.class)))
                .thenAnswer(invocation -> {
                    Field field = invocation.getArgument(0);
                    field.setId(10L);
                    return field;
                });

        FieldResponse response = fieldService.create(1L, fieldRequest("Tomates"), USER_EMAIL);

        assertThat(response.getName()).isEqualTo("Tomates");
        assertThat(response.getFarmId()).isEqualTo(1L);
    }

    @Test
    void updateOwnedField() {
        Field field = field(10L, USER_EMAIL, "Old");
        when(fieldRepository.findById(10L)).thenReturn(Optional.of(field));
        when(fieldRepository.save(field)).thenReturn(field);

        FieldResponse response = fieldService.update(10L, fieldRequest("New"), USER_EMAIL);

        assertThat(response.getName()).isEqualTo("New");
    }

    @Test
    void deleteOwnedField() {
        Field field = field(10L, USER_EMAIL, "Mine");
        when(fieldRepository.findById(10L)).thenReturn(Optional.of(field));

        fieldService.delete(10L, USER_EMAIL);

        verify(fieldRepository).delete(field);
    }

    @Test
    void rejectsAnotherUsersField() {
        when(fieldRepository.findById(10L)).thenReturn(Optional.of(field(10L, OTHER_EMAIL, "Other")));

        assertThatThrownBy(() -> fieldService.findById(10L, USER_EMAIL))
                .isInstanceOf(AccessDeniedException.class);
    }

    private static FieldRequest fieldRequest(String name) {
        return FieldRequest.builder()
                .name(name)
                .areaHectares(BigDecimal.TEN)
                .cropType("Tomate")
                .build();
    }

    static Field field(Long id, String ownerEmail, String name) {
        return Field.builder()
                .id(id)
                .name(name)
                .areaHectares(BigDecimal.TEN)
                .cropType("Tomate")
                .createdAt(LocalDateTime.now())
                .farm(FarmServiceTest.farm(1L, ownerEmail, "Farm"))
                .build();
    }
}
