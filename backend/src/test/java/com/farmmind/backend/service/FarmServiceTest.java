package com.farmmind.backend.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.farmmind.backend.dto.FarmRequest;
import com.farmmind.backend.dto.FarmResponse;
import com.farmmind.backend.entity.Farm;
import com.farmmind.backend.entity.Role;
import com.farmmind.backend.entity.User;
import com.farmmind.backend.exception.AccessDeniedException;
import com.farmmind.backend.mapper.FarmMapper;
import com.farmmind.backend.repository.FarmRepository;
import com.farmmind.backend.repository.UserRepository;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.Test;

class FarmServiceTest {

    private static final String USER_EMAIL = "owner@farmmind.test";
    private static final String OTHER_EMAIL = "other@farmmind.test";

    private final FarmRepository farmRepository = mock(FarmRepository.class);
    private final UserRepository userRepository = mock(UserRepository.class);
    private final FarmService farmService = new FarmServiceImpl(
            farmRepository,
            userRepository,
            new FarmMapper()
    );

    @Test
    void createAssociatesFarmToConnectedUser() {
        User user = user(USER_EMAIL);
        when(userRepository.findByEmail(USER_EMAIL)).thenReturn(Optional.of(user));
        when(farmRepository.save(org.mockito.ArgumentMatchers.any(Farm.class)))
                .thenAnswer(invocation -> {
                    Farm farm = invocation.getArgument(0);
                    farm.setId(1L);
                    return farm;
                });

        FarmResponse response = farmService.create(farmRequest("Demo"), USER_EMAIL);

        assertThat(response.getName()).isEqualTo("Demo");
        assertThat(response.getOwnerEmail()).isEqualTo(USER_EMAIL);
    }

    @Test
    void findAllReturnsOnlyConnectedUsersFarms() {
        when(userRepository.findByEmail(USER_EMAIL)).thenReturn(Optional.of(user(USER_EMAIL)));
        when(farmRepository.findByUserEmail(USER_EMAIL))
                .thenReturn(List.of(farm(1L, USER_EMAIL, "Mine")));

        List<FarmResponse> farms = farmService.findAll(USER_EMAIL);

        assertThat(farms).hasSize(1);
        assertThat(farms.getFirst().getOwnerEmail()).isEqualTo(USER_EMAIL);
    }

    @Test
    void updateOwnedFarm() {
        Farm farm = farm(1L, USER_EMAIL, "Old");
        when(userRepository.findByEmail(USER_EMAIL)).thenReturn(Optional.of(user(USER_EMAIL)));
        when(farmRepository.findById(1L)).thenReturn(Optional.of(farm));
        when(farmRepository.save(farm)).thenReturn(farm);

        FarmResponse response = farmService.update(1L, farmRequest("New"), USER_EMAIL);

        assertThat(response.getName()).isEqualTo("New");
    }

    @Test
    void deleteOwnedFarm() {
        Farm farm = farm(1L, USER_EMAIL, "Mine");
        when(userRepository.findByEmail(USER_EMAIL)).thenReturn(Optional.of(user(USER_EMAIL)));
        when(farmRepository.findById(1L)).thenReturn(Optional.of(farm));

        farmService.delete(1L, USER_EMAIL);

        verify(farmRepository).delete(farm);
    }

    @Test
    void rejectsAccessToAnotherUsersFarm() {
        when(userRepository.findByEmail(USER_EMAIL)).thenReturn(Optional.of(user(USER_EMAIL)));
        when(farmRepository.findById(1L)).thenReturn(Optional.of(farm(1L, OTHER_EMAIL, "Other")));

        assertThatThrownBy(() -> farmService.findById(1L, USER_EMAIL))
                .isInstanceOf(AccessDeniedException.class);
    }

    @Test
    void advisorCanReadAssignedFarmsOnly() {
        User advisor = user("advisor@farmmind.test", Role.ADVISOR);
        Farm assignedFarm = farm(1L, OTHER_EMAIL, "Assigned");
        assignedFarm.setAdvisor(advisor);
        when(userRepository.findByEmail(advisor.getEmail())).thenReturn(Optional.of(advisor));
        when(farmRepository.findByAdvisorEmail(advisor.getEmail())).thenReturn(List.of(assignedFarm));
        when(farmRepository.findById(1L)).thenReturn(Optional.of(assignedFarm));

        List<FarmResponse> farms = farmService.findAll(advisor.getEmail());
        FarmResponse farm = farmService.findById(1L, advisor.getEmail());

        assertThat(farms).hasSize(1);
        assertThat(farm.getAdvisorEmail()).isEqualTo(advisor.getEmail());
    }

    @Test
    void advisorCannotUpdateAssignedFarm() {
        User advisor = user("advisor@farmmind.test", Role.ADVISOR);
        Farm assignedFarm = farm(1L, OTHER_EMAIL, "Assigned");
        assignedFarm.setAdvisor(advisor);
        when(userRepository.findByEmail(advisor.getEmail())).thenReturn(Optional.of(advisor));
        when(farmRepository.findById(1L)).thenReturn(Optional.of(assignedFarm));

        assertThatThrownBy(() -> farmService.update(1L, farmRequest("Nope"), advisor.getEmail()))
                .isInstanceOf(AccessDeniedException.class);
    }

    @Test
    void adminCanReadAllFarms() {
        User admin = user("admin@farmmind.test", Role.ADMIN);
        when(userRepository.findByEmail(admin.getEmail())).thenReturn(Optional.of(admin));
        when(farmRepository.findAll()).thenReturn(List.of(
                farm(1L, USER_EMAIL, "Mine"),
                farm(2L, OTHER_EMAIL, "Other")
        ));

        List<FarmResponse> farms = farmService.findAll(admin.getEmail());

        assertThat(farms).hasSize(2);
    }

    private static FarmRequest farmRequest(String name) {
        return FarmRequest.builder()
                .name(name)
                .location("Rabat")
                .latitude(34.0209)
                .longitude(-6.8416)
                .build();
    }

    static Farm farm(Long id, String email, String name) {
        return Farm.builder()
                .id(id)
                .name(name)
                .location("Rabat")
                .latitude(34.0209)
                .longitude(-6.8416)
                .createdAt(LocalDateTime.now())
                .user(user(email))
                .build();
    }

    static User user(String email) {
        return user(email, Role.FARMER);
    }

    static User user(String email, Role role) {
        return User.builder()
                .id(1L)
                .firstName("Farm")
                .lastName("Owner")
                .email(email)
                .password("encoded")
                .role(role)
                .enabled(true)
                .createdAt(LocalDateTime.now())
                .build();
    }
}
