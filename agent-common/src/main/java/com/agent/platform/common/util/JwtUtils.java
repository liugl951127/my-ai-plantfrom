package com.agent.platform.common.util;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;

/**
 * JWT 工具类（基于 jjwt 0.12.5）。
 */
public final class JwtUtils {

    private JwtUtils() {}

    /**
     * 签发 token。
     *
     * @param secret  至少 32 字节
     * @param userId  用户 id
     * @param username 用户名
     * @param expireSeconds 过期秒
     * @return 编码后的 token
     */
    public static String createToken(String secret, Long userId, String username, long expireSeconds) {
        SecretKey key = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
        Map<String, Object> claims = new HashMap<>();
        claims.put("uid", userId);
        claims.put("uname", username);
        long now = System.currentTimeMillis();
        return Jwts.builder()
                .claims(claims)
                .issuer("my-ai-plantfrom")
                .issuedAt(new Date(now))
                .expiration(new Date(now + expireSeconds * 1000L))
                .signWith(key)
                .compact();
    }

    /**
     * 解析并校验 token。
     */
    public static Claims parse(String secret, String token) {
        SecretKey key = Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
        return Jwts.parser()
                .verifyWith(key)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }
}
