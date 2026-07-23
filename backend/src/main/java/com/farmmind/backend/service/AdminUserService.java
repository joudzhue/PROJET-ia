package com.farmmind.backend.service;

import com.farmmind.backend.dto.UserResponse;
import com.farmmind.backend.entity.Role;
import java.util.List;

public interface AdminUserService {

    List<UserResponse> findAll();

    UserResponse updateRole(Long id, Role role);

    UserResponse updateEnabled(Long id, boolean enabled);
}
