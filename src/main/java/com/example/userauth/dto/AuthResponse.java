package com.example.userauth.dto;

/**
 * Returned by register and login: a JWT token plus the user's details.
 */
public record AuthResponse(
        String token,
        UserResponse user
) {
}
