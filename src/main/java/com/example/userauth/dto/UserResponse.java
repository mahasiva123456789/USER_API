package com.example.userauth.dto;

import com.example.userauth.model.Role;
import com.example.userauth.model.User;

public record UserResponse(
        Long id,
        String username,
        Role role
) {
    public static UserResponse from(User user) {
        return new UserResponse(user.getId(), user.getUsername(), user.getRole());
    }
}
