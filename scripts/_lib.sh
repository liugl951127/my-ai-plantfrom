#!/usr/bin/env bash
# _lib.sh — 共享工具库 (source via: source "$(dirname "$0")/_lib.sh")
# 不应被直接执行。

# 颜色
GREEN='\033[32m'
RED='\033[31m'
YELLOW='\033[33m'
CYAN='\033[36m'
BLUE='\033[34m'
RESET='\033[0m'

log_info() { printf "${CYAN}[INFO]${RESET} %s\n" "$*"; }
log_ok()   { printf "${GREEN}[ OK ]${RESET} %s\n" "$*"; }
log_warn() { printf "${YELLOW}[WARN]${RESET} %s\n" "$*"; }
log_err()  { printf "${RED}[FAIL]${RESET} %s\n" "$*" >&2; }
log_step() { printf "\n${BLUE}==>%s${RESET}\n" " $*"; }

# 计算当前模块相关的路径
init_paths() {
    local module="$1"
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[1]:-$0}")" && pwd)"
    ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
    MODULE="${module}"
    MODULE_DIR="${ROOT_DIR}/${MODULE}"
    PKG_PATH="com/agent/platform/${MODULE#agent-}"
    JAVA_DIR="${MODULE_DIR}/src/main/java/${PKG_PATH}"
    RES_DIR="${MODULE_DIR}/src/main/resources"
    TEST_DIR="${MODULE_DIR}/src/test/java/${PKG_PATH}"
}

# 确保目录存在
ensure_dirs() {
    mkdir -p "${JAVA_DIR}" "${RES_DIR}" "${TEST_DIR}"
    log_ok "目录结构已就绪"
}

# 写入 pom.xml 模板
write_pom_xml() {
    local module="$1"
    local description="$2"
    local dependencies="$3"
    cat > "${MODULE_DIR}/pom.xml" <<EOF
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

    <artifactId>${module}</artifactId>
    <name>${module}</name>
    <description>${description}</description>

    <dependencies>
${dependencies}
        <dependency>
            <groupId>com.agent.platform</groupId>
            <artifactId>agent-common</artifactId>
            <version>\${project.version}</version>
        </dependency>
    </dependencies>
</project>
EOF
    log_ok "已写入 pom.xml"
}

# 写入 Application 启动类
write_application_class() {
    local module="$1"
    local class_name="$2"
    local pkg="${PKG_PATH//\//.}"
    cat > "${JAVA_DIR}/${class_name}.java" <<EOF
package ${pkg};

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.client.discovery.EnableDiscoveryClient;
import org.springframework.cloud.openfeign.EnableFeignClients;

/**
 * ${module} 启动类。
 */
@SpringBootApplication(scanBasePackages = {"${pkg}", "com.agent.platform.common"})
@EnableDiscoveryClient
@EnableFeignClients(basePackages = "com.agent.platform")
@MapperScan(basePackages = "com.agent.platform.${module#agent-}.mapper")
public class ${class_name} {
    public static void main(String[] args) {
        SpringApplication.run(${class_name}.class, args);
    }
}
EOF
    log_ok "已写入 ${class_name}.java"
}

# 写入 application.yml
write_application_yml() {
    local module="$1"
    local port="$2"
    local extra_config="$3"
    cat > "${RES_DIR}/application.yml" <<EOF
spring:
  application:
    name: ${module}
  profiles:
    active: dev
  datasource:
    url: jdbc:mysql://\${MYSQL_HOST:127.0.0.1}:\${MYSQL_PORT:3306}/agent_platform?useUnicode=true&characterEncoding=utf8&useSSL=false&serverTimezone=Asia/Shanghai&allowPublicKeyRetrieval=true
    username: \${MYSQL_USER:root}
    password: \${MYSQL_PASSWORD:root}
    driver-class-name: com.mysql.cj.jdbc.Driver
  redis:
    host: \${REDIS_HOST:127.0.0.1}
    port: \${REDIS_PORT:6379}
    password: \${REDIS_PASSWORD:}
  cloud:
    nacos:
      discovery:
        server-addr: \${NACOS_HOST:127.0.0.1}:\${NACOS_PORT:8848}
      config:
        server-addr: \${NACOS_HOST:127.0.0.1}:\${NACOS_PORT:8848}
        file-extension: yaml

server:
  port: ${port}

mybatis-plus:
  configuration:
    map-underscore-to-camel-case: true
  global-config:
    db-config:
      id-type: ASSIGN_ID
      logic-delete-field: deleted
      logic-delete-value: 1
      logic-not-delete-value: 0

logging:
  level:
    com.agent.platform: INFO
${extra_config}
EOF
    log_ok "已写入 application.yml"
}

# 写入示例 Controller
write_sample_controller() {
    local module="$1"
    local controller_name="$2"
    local desc="$3"
    local pkg="${PKG_PATH//\//.}"
    local path="/${module#agent-}"
    cat > "${JAVA_DIR}/${controller_name}.java" <<EOF
package ${pkg}.controller;

import com.agent.platform.common.R;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * ${desc}
 */
@RestController
@RequestMapping("${path}")
public class ${controller_name} {

    @GetMapping("/hello")
    public R<String> hello() {
        return R.ok("Hello from ${module}");
    }
}
EOF
    log_ok "已写入 ${controller_name}.java"
}

# 写入 README
write_readme() {
    local module="$1"
    local description="$2"
    cat > "${MODULE_DIR}/README.md" <<EOF
# ${module}

${description}

## 端口
默认 \`server.port\` 见 \`application.yml\`

## 构建 & 启动
\`\`\`bash
mvn -pl ${module} -am clean package -DskipTests
mvn -pl ${module} spring-boot:run
\`\`\`

## API
- \`GET /\` —— 健康检查
EOF
    log_ok "已写入 README.md"
}

# 标准 gen-* 完成总结
finish_gen() {
    local module="$1"
    local port="$2"
    log_ok "模块 ${module} 生成完成 ✓"
    log_info "下一步:"
    log_info "  1) cd ${module}"
    log_info "  2) mvn -pl ${module} -am clean install"
    log_info "  3) mvn -pl ${module} spring-boot:run   (端口 ${port})"
}
