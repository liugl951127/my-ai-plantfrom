package com.agent.platform.auth.service.impl;

import cn.hutool.crypto.digest.BCrypt;
import com.agent.platform.auth.dto.LoginRequest;
import com.agent.platform.auth.dto.RegisterRequest;
import com.agent.platform.auth.dto.TokenResponse;
import com.agent.platform.auth.dto.UserBrief;
import com.agent.platform.auth.entity.SysUser;
import com.agent.platform.auth.service.AuthService;
import com.agent.platform.common.exception.BusinessException;
import com.agent.platform.common.util.JwtUtils;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.util.UUID;

/**
 * 认证服务实现。
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class AuthServiceImpl implements AuthService {

    private final RedisTemplate<String, String> redisTemplate;

    @Value("${agent.jwt.access-token-expire-seconds:7200}")
    private long accessExpire;

    @Value("${agent.jwt.refresh-token-expire-seconds:604800}")
    private long refreshExpire;

    @Value("${agent.jwt.secret}")
    private String jwtSecret;

    private static final String REFRESH_KEY = "agent:auth:refresh:";

    @Override
    public TokenResponse login(LoginRequest req) {
        // TODO 真实场景查询 sys_user，本骨架给出最小可用路径
        // 这里假设存在一个用户名为 admin / 密码 admin123 的测试账号
        if (!"admin".equals(req.getUsername()) || !"admin123".equals(req.getPassword())) {
            throw new BusinessException("账号或密码错误");
        }
        Long userId = 1L;
        String username = req.getUsername();

        String access = JwtUtils.createToken(jwtSecret, userId, username, accessExpire);
        String refresh = UUID.randomUUID().toString().replace("-", "");

        redisTemplate.opsForValue().set(REFRESH_KEY + refresh, String.valueOf(userId),
                Duration.ofSeconds(refreshExpire));

        SysUser u = new SysUser();
        u.setId(userId);
        u.setUsername(username);
        u.setNickname("管理员");

        return TokenResponse.builder()
                .accessToken(access)
                .refreshToken(refresh)
                .expiresIn(accessExpire)
                .tokenType("Bearer")
                .user(toBrief(u))
                .build();
    }

    @Override
    public void register(RegisterRequest req) {
        // TODO 落库 + 唯一性校验
        log.info("register user: {}", req.getUsername());
    }

    @Override
    public TokenResponse refresh(String refreshToken) {
        String userIdStr = redisTemplate.opsForValue().get(REFRESH_KEY + refreshToken);
        if (userIdStr == null) {
            throw new BusinessException("refresh token 无效或已过期");
        }
        Long userId = Long.valueOf(userIdStr);
        // 重新颁发
        String newAccess = JwtUtils.createToken(jwtSecret, userId, "admin", accessExpire);
        return TokenResponse.builder()
                .accessToken(newAccess)
                .refreshToken(refreshToken)
                .expiresIn(accessExpire)
                .tokenType("Bearer")
                .build();
    }

    @Override
    public void logout(Long userId) {
        // 可在此按 userId 撤销其所有 refresh
        log.info("user {} logout", userId);
    }

    private UserBrief toBrief(SysUser u) {
        UserBrief b = new UserBrief();
        b.setId(u.getId());
        b.setUsername(u.getUsername());
        b.setNickname(u.getNickname());
        return b;
    }
}
