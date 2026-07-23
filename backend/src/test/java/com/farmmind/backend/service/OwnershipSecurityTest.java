package com.farmmind.backend.service;

import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import com.farmmind.backend.entity.Diagnosis;
import com.farmmind.backend.entity.Farm;
import com.farmmind.backend.entity.Field;
import com.farmmind.backend.entity.User;
import com.farmmind.backend.exception.AccessDeniedException;
import com.farmmind.backend.mapper.DiagnosisMapper;
import com.farmmind.backend.mapper.FarmMapper;
import com.farmmind.backend.mapper.FieldMapper;
import com.farmmind.backend.mapper.WeatherMapper;
import com.farmmind.backend.repository.DiagnosisRepository;
import com.farmmind.backend.repository.FarmRepository;
import com.farmmind.backend.repository.FieldRepository;
import com.farmmind.backend.repository.UserRepository;
import com.farmmind.backend.repository.WeatherRepository;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class OwnershipSecurityTest {

    private static final String USER_A_EMAIL = "user-a@farmmind.test";
    private static final String USER_B_EMAIL = "user-b@farmmind.test";

    @Test
    void userCannotReadAnotherUsersFarm() {
        FarmRepository farmRepository = mock(FarmRepository.class);
        UserRepository userRepository = mock(UserRepository.class);
        FarmService service = new FarmServiceImpl(
                farmRepository,
                userRepository,
                mock(FarmMapper.class)
        );
        Farm farm = farmOwnedBy(USER_B_EMAIL);
        when(userRepository.findByEmail(USER_A_EMAIL)).thenReturn(Optional.of(user(USER_A_EMAIL)));
        when(farmRepository.findById(1L)).thenReturn(Optional.of(farm));

        assertThatThrownBy(() -> service.findById(1L, USER_A_EMAIL))
                .isInstanceOf(AccessDeniedException.class);
    }

    @Test
    void userCannotReadAnotherUsersField() {
        FieldRepository fieldRepository = mock(FieldRepository.class);
        FieldService service = new FieldServiceImpl(
                fieldRepository,
                mock(FarmRepository.class),
                mock(FieldMapper.class)
        );
        Field field = Field.builder()
                .id(10L)
                .farm(farmOwnedBy(USER_B_EMAIL))
                .build();
        when(fieldRepository.findById(10L)).thenReturn(Optional.of(field));

        assertThatThrownBy(() -> service.findById(10L, USER_A_EMAIL))
                .isInstanceOf(AccessDeniedException.class);
    }

    @Test
    void userCannotDeleteAnotherUsersDiagnosis() {
        DiagnosisRepository diagnosisRepository = mock(DiagnosisRepository.class);
        DiagnosisService service = new DiagnosisServiceImpl(
                diagnosisRepository,
                mock(FieldRepository.class),
                mock(DiagnosisMapper.class),
                mock(AiDiagnosisClient.class),
                mock(DiagnosisImageStorageService.class),
                mock(AlertService.class)
        );
        Field field = Field.builder()
                .id(20L)
                .farm(farmOwnedBy(USER_B_EMAIL))
                .build();
        Diagnosis diagnosis = Diagnosis.builder()
                .id(30L)
                .field(field)
                .build();
        when(diagnosisRepository.findById(30L)).thenReturn(Optional.of(diagnosis));

        assertThatThrownBy(() -> service.delete(30L, USER_A_EMAIL))
                .isInstanceOf(AccessDeniedException.class);
    }

    @Test
    void userCannotReadAnotherUsersWeather() {
        FarmRepository farmRepository = mock(FarmRepository.class);
        WeatherService service = new WeatherServiceImpl(
                mock(WeatherRepository.class),
                farmRepository,
                mock(WeatherMapper.class),
                mock(AlertService.class)
        );
        Farm farm = farmOwnedBy(USER_B_EMAIL);
        when(farmRepository.findById(40L)).thenReturn(Optional.of(farm));

        assertThatThrownBy(() -> service.findLatestByFarmId(40L, USER_A_EMAIL))
                .isInstanceOf(AccessDeniedException.class);
    }

    private static Farm farmOwnedBy(String email) {
        User user = User.builder()
                .id(1L)
                .email(email)
                .role(com.farmmind.backend.entity.Role.FARMER)
                .enabled(true)
                .build();
        return Farm.builder()
                .id(1L)
                .user(user)
                .build();
    }

    private static User user(String email) {
        return User.builder()
                .id(99L)
                .email(email)
                .role(com.farmmind.backend.entity.Role.FARMER)
                .enabled(true)
                .build();
    }
}
