#!/usr/bin/env bash
# gen-auth.sh — 生成 agent-auth 模块（认证服务：OAuth2 + JWT）
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

init_paths "agent-auth"
log_step "生成 ${MODULE}"

ensure_dirs

DEPENDENCIES='        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-security</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-oauth2-resource-server</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-redis</artifactId>
        </dependency>
        <dependency>
            <groupId>com.baomidou</groupId>
            <artifactId>mybatis-plus-spring-boot3-starter</artifactId>
        </dependency>
        <dependency>
            <groupId>com.mysql</groupId>
            <artifactId>mysql-connector-j</artifactId>
        </dependency>
        <dependency>
            <groupId>io.jsonwebtoken</groupId>
            <artifactId>jjwt-api</artifactId>
        </dependency>
        <dependency>
            <groupId>io.jsonwebtoken</groupId>
            <artifactId>jjwt-impl</artifactId>
            <scope>runtime</scope>
        </dependency>
        <dependency>
            <groupId>io.jsonwebtoken</groupId>
            <artifactId>jjwt-jackson</artifactId>
            <scope>runtime</scope>
        </dependency>
        <dependency>
            <groupId>org.redisson</groupId>
            <artifactId>redisson-spring-boot-starter</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-alibaba-nacos-discovery</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-alibaba-nacos-config</artifactId>
        </dependency>
        <dependency>
            <groupId>org.projectlombok</groupId>
            <artifactId>lombok</artifactId>
            <optional>true</optional>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>'
write_pom_xml "${MODULE}" "认证服务：OAuth2 + JWT + 登录" "${DEPENDENCIES}"

write_application_class "${MODULE}" "AuthApplication"
write_application_yml "${MODULE}" "9002" ""

# Controller
mkdir -p "${JAVA_DIR}/controller"
cat > "${JAVA_DIR}/controller/AuthController.java" <<'EOF'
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
EOF
log_ok "已写入 AuthController.java"

write_readme "${MODULE}" "认证服务：OAuth2 / JWT 签发与校验"

finish_gen "${MODULE}" "9002"
