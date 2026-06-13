#!/usr/bin/env bash
# gen-model.sh — 生成 agent-model 模块（大模型接入：多模型路由/适配/计费）
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

init_paths "agent-model"
log_step "生成 ${MODULE}"

ensure_dirs

DEPENDENCIES='        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-webflux</artifactId>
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
            <groupId>org.springframework.ai</groupId>
            <artifactId>spring-ai-openai-spring-boot-starter</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-alibaba-nacos-discovery</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-openfeign</artifactId>
        </dependency>
        <dependency>
            <groupId>org.redisson</groupId>
            <artifactId>redisson-spring-boot-starter</artifactId>
        </dependency>
        <dependency>
            <groupId>cn.hutool</groupId>
            <artifactId>hutool-all</artifactId>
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
            <groupId>io.projectreactor</groupId>
            <artifactId>reactor-test</artifactId>
            <scope>test</scope>
        </dependency>'
write_pom_xml "${MODULE}" "大模型接入：多模型路由/适配/计费" "${DEPENDENCIES}"

write_application_class "${MODULE}" "ModelApplication"
write_application_yml "${MODULE}" "9004" ""

mkdir -p "${JAVA_DIR}/controller" "${JAVA_DIR}/service" "${JAVA_DIR}/provider" "${JAVA_DIR}/entity"

# 实体
cat > "${JAVA_DIR}/entity/MdlModel.java" <<'EOF'
package com.agent.platform.model.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("mdl_model")
public class MdlModel {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private String code;
    private String provider;
    private String name;
    private String apiBase;
    private String apiKey;
    private Long priceInput;
    private Long priceOutput;
    private Integer status;
}
EOF
log_ok "已写入 MdlModel.java"

# Provider 接口
cat > "${JAVA_DIR}/provider/LlmProvider.java" <<'EOF'
package com.agent.platform.model.provider;

import reactor.core.publisher.Flux;
import java.util.Map;

/**
 * LLM 提供商 SPI。
 */
public interface LlmProvider {
    String name();
    Flux<String> chatStream(String model, java.util.List<Map<String, String>> messages, Map<String, Object> options);
    String chat(String model, java.util.List<Map<String, String>> messages, Map<String, Object> options);
}
EOF
log_ok "已写入 LlmProvider.java"

# OpenAI 实现
cat > "${JAVA_DIR}/provider/OpenAiProvider.java" <<'EOF'
package com.agent.platform.model.provider;

import org.springframework.stereotype.Component;
import reactor.core.publisher.Flux;
import java.util.List;
import java.util.Map;

/**
 * OpenAI / 兼容协议 Provider 骨架。
 */
@Component
public class OpenAiProvider implements LlmProvider {
    @Override public String name() { return "openai"; }
    @Override
    public Flux<String> chatStream(String model, List<Map<String, String>> messages, Map<String, Object> options) {
        return Flux.just("[stub stream] model=" + model);
    }
    @Override
    public String chat(String model, List<Map<String, String>> messages, Map<String, Object> options) {
        return "[stub reply] model=" + model;
    }
}
EOF
log_ok "已写入 OpenAiProvider.java"

# 路由
cat > "${JAVA_DIR}/service/ModelRouterService.java" <<'EOF'
package com.agent.platform.model.service;

import com.agent.platform.model.provider.LlmProvider;
import org.springframework.stereotype.Service;
import java.util.List;
import java.util.Map;

@Service
public class ModelRouterService {
    private final List<LlmProvider> providers;
    public ModelRouterService(List<LlmProvider> providers) { this.providers = providers; }

    public LlmProvider route(String provider) {
        return providers.stream()
                .filter(p -> p.name().equalsIgnoreCase(provider))
                .findFirst()
                .orElseThrow(() -> new IllegalArgumentException("provider not found: " + provider));
    }
}
EOF
log_ok "已写入 ModelRouterService.java"

# Controller
cat > "${JAVA_DIR}/controller/ModelController.java" <<'EOF'
package com.agent.platform.model.controller;

import com.agent.platform.common.R;
import com.agent.platform.model.provider.LlmProvider;
import com.agent.platform.model.service.ModelRouterService;
import org.springframework.web.bind.annotation.*;
import reactor.core.publisher.Flux;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/model")
public class ModelController {
    private final ModelRouterService router;
    public ModelController(ModelRouterService router) { this.router = router; }

    @PostMapping("/chat")
    public R<String> chat(@RequestBody Map<String, Object> body) {
        LlmProvider p = router.route((String) body.get("provider"));
        @SuppressWarnings("unchecked")
        List<Map<String, String>> msgs = (List<Map<String, String>>) body.get("messages");
        return R.ok(p.chat((String) body.get("model"), msgs, body));
    }

    @PostMapping("/chat/stream")
    public Flux<String> chatStream(@RequestBody Map<String, Object> body) {
        LlmProvider p = router.route((String) body.get("provider"));
        @SuppressWarnings("unchecked")
        List<Map<String, String>> msgs = (List<Map<String, String>>) body.get("messages");
        return p.chatStream((String) body.get("model"), msgs, body);
    }
}
EOF
log_ok "已写入 ModelController.java"

write_readme "${MODULE}" "大模型接入：多模型路由 / 适配 / 计费"

finish_gen "${MODULE}" "9004"
