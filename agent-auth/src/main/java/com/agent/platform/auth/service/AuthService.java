package com.agent.platform.auth.service;

import com.agent.platform.auth.dto.LoginRequest;
import com.agent.platform.auth.dto.RegisterRequest;
import com.agent.platform.auth.dto.TokenResponse;

/**
 * 认证服务接口。
 */
public interface AuthService {

    /**
     * 登录。
     *
     * @param req 登录请求
     * @return token 与用户信息
     */
    TokenResponse login(LoginRequest req);

    /**
     * 注册。
     */
    void register(RegisterRequest req);

    /**
     * 刷新 token。
     */
    TokenResponse refresh(String refreshToken);

    /**
     * 登出（撤销 refresh token）。
     */
    void logout(Long userId);
}
