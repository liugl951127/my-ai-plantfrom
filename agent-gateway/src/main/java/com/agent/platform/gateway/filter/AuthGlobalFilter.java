package com.agent.platform.gateway.filter;

import org.springframework.cloud.gateway.filter.GatewayFilterChain;
import org.springframework.cloud.gateway.filter.GlobalFilter;
import org.springframework.core.Ordered;
import org.springframework.http.HttpStatus;
import org.springframework.http.server.reactive.ServerHttpRequest;
import org.springframework.http.server.reactive.ServerHttpResponse;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

/**
 * 全局鉴权占位过滤器。生产环境对接 agent-auth 校验 JWT。
 */
@Component
public class AuthGlobalFilter implements GlobalFilter, Ordered {
    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        ServerHttpRequest req = exchange.getRequest();
        String path = req.getURI().getPath();
        if (path.startsWith("/api/auth/") || path.contains("/health") || path.contains("/public/")) {
            return chain.filter(exchange);
        }
        // TODO: 解析 Authorization 头，调用 agent-auth 校验 token
        return chain.filter(exchange);
    }

    @Override
    public int getOrder() { return -100; }
}
