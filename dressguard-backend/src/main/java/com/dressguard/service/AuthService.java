package com.dressguard.service;

import com.dressguard.dto.AuthResponse;
import com.dressguard.dto.LoginRequest;
import com.dressguard.dto.RegisterRequest;

public interface AuthService {
    AuthResponse login(LoginRequest request);
    AuthResponse register(RegisterRequest request);
    AuthResponse getCurrentUserProfile(String username);
}

