package com.example.userauth.dto;

import com.example.userauth.model.Role;
import jakarta.validation.constraints.NotNull;

public record UpdateRoleRequest(
        @NotNull(message = "role is required (USER or ADMIN)")
        Role role
) {
}
