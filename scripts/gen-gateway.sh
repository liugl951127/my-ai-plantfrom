#!/usr/bin/env bash
# gen-gateway.sh — 生成 agent-gateway 模块（Spring Cloud Gateway 网关）
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

init_paths "agent-gateway"
log_step "生成 ${MODULE}"

ensure_dirs

DEPENDENCIES='        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-gateway</artifactId>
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
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-loadbalancer</artifactId>
        </dependency>
        <dependency>
            <groupId>com.alibaba.cloud</groupId>
            <artifactId>spring-cloud-starter-alibaba-sentinel</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-openfeign</artifactId>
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
            <groupId>org.projectlombok</groupId>
            <artifactId>lombok</artifactId>
            <optional>true</optional>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-contract-stub-runner</artifactId>
            <scope>test</scope>
        </dependency>'
write_pom_xml "${MODULE}" "Spring Cloud Gateway 网关：路由、鉴权、限流、统一入口" "${DEPENDENCIES}"

write_application_class "${MODULE}" "GatewayApplication"
write_application_yml "${MODULE}" "9001" ""

# 网关路由占位配置
cat > "${RES_DIR}/application-dev.yml" <<'EOF'
spring:
  cloud:
    gateway:
      discovery:
        locator:
          enabled: true
      routes:
        - id: agent-auth
          uri: lb://agent-auth
          predicates:
            - Path=/api/auth/**
        - id: agent-system
          uri: lb://agent-system
          predicates:
            - Path=/api/system/**
        - id: agent-conversation
          uri: lb://agent-conversation
          predicates:
            - Path=/api/conversation/**
        - id: agent-agent
          uri: lb://agent-agent
          predicates:
            - Path=/api/agent/**
        - id: agent-workflow
          uri: lb://agent-workflow
          predicates:
            - Path=/api/workflow/**
        - id: agent-knowledge
          uri: lb://agent-knowledge
          predicates:
            - Path=/api/knowledge/**
        - id: agent-tool
          uri: lb://agent-tool
          predicates:
            - Path=/api/tool/**
        - id: agent-file
          uri: lb://agent-file
          predicates:
            - Path=/api/file/**
        - id: agent-model
          uri: lb://agent-model
          predicates:
            - Path=/api/model/**
        - id: agent-monitor
          uri: lb://agent-monitor
          predicates:
            - Path=/api/monitor/**
EOF
log_ok "已写入 application-dev.yml (路由表)"

# 全局鉴权过滤器
mkdir -p "${JAVA_DIR}/filter"
cat > "${JAVA_DIR}/filter/AuthGlobalFilter.java" <<'EOF'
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
EOF
log_ok "已写入 AuthGlobalFilter.java"

write_sample_controller "${MODULE}" "GatewayController" "网关健康检查"

write_readme "${MODULE}" "Spring Cloud Gateway 网关服务"

finish_gen "${MODULE}" "9001"
