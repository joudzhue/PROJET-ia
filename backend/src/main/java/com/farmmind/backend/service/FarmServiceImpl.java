package com.farmmind.backend.service;

import com.farmmind.backend.dto.FarmRequest;
import com.farmmind.backend.dto.FarmMapResponse;
import com.farmmind.backend.dto.FarmResponse;
import com.farmmind.backend.entity.Farm;
import com.farmmind.backend.entity.Role;
import com.farmmind.backend.entity.User;
import com.farmmind.backend.exception.AccessDeniedException;
import com.farmmind.backend.exception.ResourceNotFoundException;
import com.farmmind.backend.mapper.FarmMapper;
import com.farmmind.backend.repository.FarmRepository;
import com.farmmind.backend.repository.UserRepository;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class FarmServiceImpl implements FarmService {

    private final FarmRepository farmRepository;
    private final UserRepository userRepository;
    private final FarmMapper farmMapper;

    @Override
    @Transactional(readOnly = true)
    public List<FarmResponse> findAll(String userEmail) {
        User user = findUserByEmail(userEmail);
        return findAccessibleFarms(user)
                .stream()
                .map(farmMapper::toResponse)
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public List<FarmMapResponse> findAllForMap(String userEmail) {
        User user = findUserByEmail(userEmail);
        return findAccessibleFarms(user)
                .stream()
                .filter(farm -> farm.getLatitude() != null && farm.getLongitude() != null)
                .map(farmMapper::toMapResponse)
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public FarmResponse findById(Long id, String userEmail) {
        return farmMapper.toResponse(findAccessibleFarmById(id, userEmail));
    }

    @Override
    @Transactional
    public FarmResponse create(FarmRequest request, String userEmail) {
        User user = findUserByEmail(userEmail);
        Farm farm = farmMapper.toEntity(request, user);
        return farmMapper.toResponse(farmRepository.save(farm));
    }

    @Override
    @Transactional
    public FarmResponse update(Long id, FarmRequest request, String userEmail) {
        Farm farm = findWritableFarmById(id, userEmail);
        farmMapper.updateEntity(farm, request);
        return farmMapper.toResponse(farmRepository.save(farm));
    }

    @Override
    @Transactional
    public void delete(Long id, String userEmail) {
        Farm farm = findWritableFarmById(id, userEmail);
        farmRepository.delete(farm);
    }

    private Farm findFarmById(Long id) {
        return farmRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Farm not found"));
    }

    private Farm findAccessibleFarmById(Long id, String userEmail) {
        User user = findUserByEmail(userEmail);
        Farm farm = findFarmById(id);
        if (!canAccessFarm(user, farm)) {
            throw new AccessDeniedException("Access denied to farm");
        }
        return farm;
    }

    private Farm findWritableFarmById(Long id, String userEmail) {
        User user = findUserByEmail(userEmail);
        Farm farm = findFarmById(id);
        if (!canWriteFarm(user, farm)) {
            throw new AccessDeniedException("Access denied to farm");
        }
        return farm;
    }

    private List<Farm> findAccessibleFarms(User user) {
        if (user.getRole() == Role.ADMIN) {
            return farmRepository.findAll();
        }

        if (user.getRole() == Role.ADVISOR) {
            return farmRepository.findByAdvisorEmail(user.getEmail());
        }

        return farmRepository.findByUserEmail(user.getEmail());
    }

    private boolean canAccessFarm(User user, Farm farm) {
        if (user.getRole() == Role.ADMIN) {
            return true;
        }

        if (farm.getUser().getEmail().equals(user.getEmail())) {
            return true;
        }

        return user.getRole() == Role.ADVISOR
                && farm.getAdvisor() != null
                && farm.getAdvisor().getEmail().equals(user.getEmail());
    }

    private boolean canWriteFarm(User user, Farm farm) {
        return user.getRole() == Role.ADMIN
                || farm.getUser().getEmail().equals(user.getEmail());
    }

    private User findUserByEmail(String email) {
        return userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));
    }
}
