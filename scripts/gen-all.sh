#!/usr/bin/env bash
# gen-all.sh — 顺序调用所有 gen-<module>.sh 生成完整多模块项目
# 失败立即退出 (set -e)
set -e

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

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "${SCRIPT_DIR}/.."   # ROOT_DIR

# 顶层父 pom.xml
PARENT_POM="pom.xml"
log_step "生成顶层 pom.xml"
cat > "${PARENT_POM}" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0
                             http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <groupId>com.agent.platform</groupId>
    <artifactId>my-ai-plantfrom</artifactId>
    <version>1.0.0-SNAPSHOT</version>
    <packaging>pom</packaging>
    <name>my-ai-plantfrom</name>
    <description>My AI Platform</description>

    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.2.4</version>
        <relativePath/>
    </parent>

    <properties>
        <java.version>17</java.version>
        <maven.compiler.source>17</maven.compiler.source>
        <maven.compiler.target>17</maven.compiler.target>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
        <mybatis-plus.version>3.5.5</mybatis-plus.version>
        <spring-cloud.version>2023.0.1</spring-cloud.version>
        <spring-cloud-alibaba.version>2023.0.1.0</spring-cloud-alibaba.version>
        <redisson.version>3.27.2</redisson.version>
        <hutool.version>5.8.25</hutool.version>
    </properties>

    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>org.springframework.cloud</groupId>
                <artifactId>spring-cloud-dependencies</artifactId>
                <version>${spring-cloud.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
            <dependency>
                <groupId>com.alibaba.cloud</groupId>
                <artifactId>spring-cloud-alibaba-dependencies</artifactId>
                <version>${spring-cloud-alibaba.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
            <dependency>
                <groupId>com.baomidou</groupId>
                <artifactId>mybatis-plus-bom</artifactId>
                <version>${mybatis-plus.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
            <dependency>
                <groupId>org.redisson</groupId>
                <artifactId>redisson-bom</artifactId>
                <version>${redisson.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
        </dependencies>
    </dependencyManagement>

    <modules>
        <module>agent-common</module>
        <module>agent-gateway</module>
        <module>agent-auth</module>
        <module>agent-system</module>
        <module>agent-file</module>
        <module>agent-model</module>
        <module>agent-agent</module>
        <module>agent-conversation</module>
        <module>agent-workflow</module>
        <module>agent-knowledge</module>
        <module>agent-tool</module>
        <module>agent-monitor</module>
    </modules>

    <build>
        <pluginManagement>
            <plugins>
                <plugin>
                    <groupId>org.springframework.boot</groupId>
                    <artifactId>spring-boot-maven-plugin</artifactId>
                    <configuration>
                        <excludes>
                            <exclude>
                                <groupId>org.projectlombok</groupId>
                                <artifactId>lombok</artifactId>
                            </exclude>
                        </excludes>
                    </configuration>
                </plugin>
            </plugins>
        </pluginManagement>
    </build>
</project>
EOF
log_ok "顶层 pom.xml 已生成"

# .gitignore
cat > ".gitignore" <<'EOF'
target/
.idea/
.vscode/
*.iml
*.log
*.class
.DS_Store
node_modules/
dist/
.env
.env.local
EOF
log_ok ".gitignore 已生成"

# docker-compose.yml
log_step "生成 docker-compose.yml"
cat > "docker-compose.yml" <<'EOF'
version: "3.9"

services:
  mysql:
    image: mysql:8.0
    container_name: my-ai-plantfrom-mysql
    restart: unless-stopped
    environment:
      MYSQL_ROOT_PASSWORD: root
      MYSQL_DATABASE: agent_platform
    ports: ["3306:3306"]
    volumes:
      - mysql_data:/var/lib/mysql
      - ./sql:/docker-entrypoint-initdb.d
    healthcheck:
      test: ["CMD", "mysqladmin", "ping", "-uroot", "-proot"]
      interval: 10s
      timeout: 5s
      retries: 10

  redis:
    image: redis:7-alpine
    container_name: my-ai-plantfrom-redis
    restart: unless-stopped
    ports: ["6379:6379"]
    healthcheck:
      test: ["CMD", "redis-cli", "ping"]
      interval: 10s
      timeout: 3s
      retries: 10

  elasticsearch:
    image: docker.elastic.co/elasticsearch/elasticsearch:8.13.0
    container_name: my-ai-plantfrom-es
    restart: unless-stopped
    environment:
      - discovery.type=single-node
      - xpack.security.enabled=false
      - ES_JAVA_OPTS=-Xms512m -Xmx512m
    ports: ["9200:9200"]
    volumes:
      - es_data:/usr/share/elasticsearch/data

  nacos:
    image: nacos/nacos-server:v2.3.2
    container_name: my-ai-plantfrom-nacos
    restart: unless-stopped
    environment:
      MODE: standalone
      JVM_XMS: 256m
      JVM_XMX: 256m
    ports: ["8848:8848", "9848:9848"]

volumes:
  mysql_data:
  es_data:
EOF
log_ok "docker-compose.yml 已生成"

# 顶层 README
cat > "README.md" <<'EOF'
# My AI Platform

Spring Boot 3.2 + Spring Cloud 2023 + Vue 3 多模块项目。

## 模块
| 模块 | 端口 | 职责 |
|------|------|------|
| agent-common      | -    | 公共组件 |
| agent-gateway     | 9001 | 网关 |
| agent-auth        | 9002 | 认证 |
| agent-system      | 9003 | 系统管理 |
| agent-model       | 9004 | 大模型 |
| agent-agent       | 9005 | 智能体 |
| agent-conversation| 9006 | 对话 |
| agent-workflow    | 9007 | 工作流 |
| agent-knowledge   | 9008 | 知识库 |
| agent-tool        | 9009 | 工具 |
| agent-file        | 9010 | 文件 |
| agent-monitor     | 9011 | 监控 |
| agent-ui          | 5173 | 前端 |

## 快速开始
```bash
./scripts/install-all.sh     # 检查依赖
./scripts/gen-all.sh         # 生成所有模块
./scripts/init-db.sh         # 初始化数据库
./scripts/start-all.sh       # 一键启动
```

## 开发
```bash
./scripts/dev.sh             # 开发模式
```

## 构建
```bash
./scripts/build-all.sh       # 全量构建
```
EOF
log_ok "顶层 README.md 已生成"

# 顺序执行所有 gen-<module>.sh
MODULES=(
    gen-common
    gen-gateway
    gen-auth
    gen-system
    gen-model
    gen-agent
    gen-conversation
    gen-workflow
    gen-knowledge
    gen-tool
    gen-file
    gen-monitor
    gen-ui
)

log_step "顺序生成所有模块 (${#MODULES[@]} 个)"
for m in "${MODULES[@]}"; do
    log_info "运行: ./scripts/${m}.sh"
    if ! bash "${SCRIPT_DIR}/${m}.sh"; then
        log_err "${m}.sh 失败, 终止"
        exit 1
    fi
    log_ok "${m}.sh 完成"
done

log_step "全部完成 ✓"
log_ok "已生成 ${#MODULES[@]} 个模块 + 顶层 pom.xml + docker-compose.yml"
log_info "下一步:"
log_info "  1) ./scripts/init-db.sh    # 初始化数据库"
log_info "  2) ./scripts/start-all.sh  # 一键启动"
log_info "  或: mvn clean install -DskipTests"
