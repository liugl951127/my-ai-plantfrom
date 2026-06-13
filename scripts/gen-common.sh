#!/usr/bin/env bash
# gen-common.sh — 生成 agent-common 模块（公共组件：统一响应、异常、工具类）
# 用法: ./gen-common.sh
# 可重复执行 (idempotent)
set -e

# ---------- 颜色 / 日志 ----------
GREEN='\033[32m'
RED='\033[31m'
YELLOW='\033[33m'
CYAN='\033[36m'
RESET='\033[0m'

log_info() { printf "${CYAN}[INFO]${RESET} %s\n" "$*"; }
log_ok()   { printf "${GREEN}[ OK ]${RESET} %s\n" "$*"; }
log_warn() { printf "${YELLOW}[WARN]${RESET} %s\n" "$*"; }
log_err()  { printf "${RED}[FAIL]${RESET} %s\n" "$*" >&2; }

# ---------- 路径 ----------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
MODULE="agent-common"
MODULE_DIR="${ROOT_DIR}/${MODULE}"
PKG_PATH="com/agent/platform/common"
JAVA_DIR="${MODULE_DIR}/src/main/java/${PKG_PATH}"
RES_DIR="${MODULE_DIR}/src/main/resources"
TEST_DIR="${MODULE_DIR}/src/test/java/${PKG_PATH}"

log_info "开始生成模块: ${MODULE}"
log_info "目标目录: ${MODULE_DIR}"

# ---------- 创建目录结构 ----------
mkdir -p "${JAVA_DIR}" "${RES_DIR}" "${TEST_DIR}"
log_ok "目录结构已就绪"

# ---------- pom.xml ----------
cat > "${MODULE_DIR}/pom.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0
                             http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>com.agent.platform</groupId>
        <artifactId>my-ai-plantfrom</artifactId>
        <version>1.0.0-SNAPSHOT</version>
        <relativePath>../pom.xml</relativePath>
    </parent>

    <artifactId>agent-common</artifactId>
    <name>agent-common</name>
    <description>公共组件：统一响应、异常、工具类、常量</description>

    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-validation</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-json</artifactId>
        </dependency>
        <dependency>
            <groupId>org.projectlombok</groupId>
            <artifactId>lombok</artifactId>
            <optional>true</optional>
        </dependency>
        <dependency>
            <groupId>io.swagger.core.v3</groupId>
            <artifactId>swagger-annotations-jakarta</artifactId>
        </dependency>
        <dependency>
            <groupId>org.apache.commons</groupId>
            <artifactId>commons-lang3</artifactId>
        </dependency>
        <dependency>
            <groupId>com.fasterxml.jackson.core</groupId>
            <artifactId>jackson-databind</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>
</project>
EOF
log_ok "已写入 pom.xml"

# ---------- 启动类（公共模块不需要 Spring Boot 启动，但保留为常量定义） ----------
cat > "${JAVA_DIR}/CommonApplication.java" <<'EOF'
package com.agent.platform.common;

/**
 * 公共模块占位类。
 * 真正的 Spring Boot 启动类在其他业务模块。
 */
public final class CommonApplication {
    private CommonApplication() {}

    public static final String MODULE_NAME = "agent-common";
    public static final String VERSION = "1.0.0-SNAPSHOT";
}
EOF
log_ok "已写入 CommonApplication.java"

# ---------- 统一响应 R ----------
cat > "${JAVA_DIR}/R.java" <<'EOF'
package com.agent.platform.common;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import java.io.Serializable;

/**
 * 统一响应包装。
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class R<T> implements Serializable {
    private int code;
    private String message;
    private T data;
    private long timestamp = System.currentTimeMillis();

    public static <T> R<T> ok() { return new R<>(0, "success", null, System.currentTimeMillis()); }
    public static <T> R<T> ok(T data) { return new R<>(0, "success", data, System.currentTimeMillis()); }
    public static <T> R<T> ok(String msg, T data) { return new R<>(0, msg, data, System.currentTimeMillis()); }

    public static <T> R<T> fail(int code, String msg) { return new R<>(code, msg, null, System.currentTimeMillis()); }
    public static <T> R<T> fail(String msg) { return new R<>(500, msg, null, System.currentTimeMillis()); }
}
EOF
log_ok "已写入 R.java"

# ---------- 业务异常 ----------
cat > "${JAVA_DIR}/BizException.java" <<'EOF'
package com.agent.platform.common;

import lombok.Getter;

/**
 * 业务异常。
 */
@Getter
public class BizException extends RuntimeException {
    private final int code;
    public BizException(String message) { super(message); this.code = 500; }
    public BizException(int code, String message) { super(message); this.code = code; }
}
EOF
log_ok "已写入 BizException.java"

# ---------- 全局异常处理基类 ----------
cat > "${JAVA_DIR}/GlobalExceptionHandler.java" <<'EOF'
package com.agent.platform.common;

import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestControllerAdvice;

/**
 * 全局异常处理基类。其他模块可继承并 @Primary 覆盖。
 */
@RestControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(BizException.class)
    @ResponseStatus(HttpStatus.OK)
    public R<Void> handleBiz(BizException ex, HttpServletResponse resp) {
        resp.setStatus(ex.getCode() >= 400 && ex.getCode() < 600 ? ex.getCode() : 200);
        return R.fail(ex.getCode(), ex.getMessage());
    }

    @ExceptionHandler(IllegalArgumentException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public R<Void> handleIllegal(IllegalArgumentException ex) {
        return R.fail(400, ex.getMessage());
    }

    @ExceptionHandler(Exception.class)
    @ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
    public R<Void> handleAny(Exception ex) {
        return R.fail(500, "internal error: " + ex.getMessage());
    }
}
EOF
log_ok "已写入 GlobalExceptionHandler.java"

# ---------- 工具类 ID ----------
cat > "${JAVA_DIR}/IdUtils.java" <<'EOF'
package com.agent.platform.common;

import java.util.UUID;

/**
 * ID 工具类。
 */
public final class IdUtils {
    private IdUtils() {}
    public static String uuid() { return UUID.randomUUID().toString().replace("-", ""); }
    public static String uuidWithPrefix(String prefix) { return prefix + "_" + uuid(); }
}
EOF
log_ok "已写入 IdUtils.java"

# ---------- 示例 Controller ----------
cat > "${JAVA_DIR}/HealthController.java" <<'EOF'
package com.agent.platform.common;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 健康检查。
 */
@RestController
@RequestMapping("/health")
public class HealthController {
    @GetMapping("/ping")
    public R<String> ping() {
        return R.ok("pong from " + CommonApplication.MODULE_NAME);
    }
}
EOF
log_ok "已写入 HealthController.java"

# ---------- application.yml ----------
cat > "${RES_DIR}/application.yml" <<'EOF'
spring:
  application:
    name: my-ai-plantfrom-common
  profiles:
    active: dev
  jackson:
    date-format: yyyy-MM-dd HH:mm:ss
    time-zone: GMT+8
    default-property-inclusion: non_null

server:
  port: 9000

logging:
  level:
    com.agent.platform: INFO
  pattern:
    console: "%clr(%d{HH:mm:ss.SSS}){blue} %clr(%-5p) %clr([%t]){yellow} %clr(%-40.40logger{39}){cyan} : %m%n"
EOF
log_ok "已写入 application.yml"

# ---------- README ----------
cat > "${MODULE_DIR}/README.md" <<EOF
# ${MODULE}

公共组件模块。

## 责任
- 统一响应 \`R<T>\`
- 业务异常 \`BizException\`
- 全局异常处理 \`GlobalExceptionHandler\`
- 工具类 \`IdUtils\`
- 健康检查 \`HealthController\`

## 构建
\`\`\`bash
mvn -pl ${MODULE} -am clean install
\`\`\`
EOF
log_ok "已写入 README.md"

log_ok "模块 ${MODULE} 生成完成 ✓"
log_info "下一步: mvn -pl ${MODULE} -am clean install"
