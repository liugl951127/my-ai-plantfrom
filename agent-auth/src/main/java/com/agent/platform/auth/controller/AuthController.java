package com.agent.platform.auth.controller;

import com.agent.platform.common.R;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * 认证 Controller (登录 / 刷新 / 注销)。
 */
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    @PostMapping("/login")
    public R<Map<String, String>> login(@RequestBody Map<String, String> body) {
        // TODO: 调 sys_user 校验，签发 JWT
        String token = "stub-jwt-token-for-" + body.getOrDefault("username", "anonymous");
        return R.ok(Map.of("access_token", token, "token_type", "Bearer"));
    }

    @PostMapping("/refresh")
    public R<Map<String, String>> refresh(@RequestBody Map<String, String> body) {
        return R.ok(Map.of("access_token", "refreshed-stub"));
    }

    @PostMapping("/logout")
    public R<Void> logout() {
        return R.ok();
    }
}
