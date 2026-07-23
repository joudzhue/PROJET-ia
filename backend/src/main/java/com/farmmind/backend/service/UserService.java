package com.farmmind.backend.service;

import com.farmmind.backend.dto.PasswordChangeRequest;
import com.farmmind.backend.dto.UserResponse;
import com.farmmind.backend.dto.UserUpdateRequest;

public interface UserService {

    UserResponse me(String email);

    UserResponse updateMe(String email, UserUpdateRequest request);

    void changePassword(String email, PasswordChangeRequest request);
}
