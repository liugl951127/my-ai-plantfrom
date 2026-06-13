#!/usr/bin/env bash
# gen-agent.sh — 生成 agent-agent 模块（智能体管理：Agent CRUD/版本/发布）
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

init_paths "agent-agent"
log_step "生成 ${MODULE}"

ensure_dirs

DEPENDENCIES='        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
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
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-redis</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-validation</artifactId>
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
            <groupId>org.projectlombok</groupId>
            <artifactId>lombok</artifactId>
            <optional>true</optional>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>'
write_pom_xml "${MODULE}" "智能体管理：Agent CRUD / 版本 / 发布" "${DEPENDENCIES}"

write_application_class "${MODULE}" "AgentApplication"
write_application_yml "${MODULE}" "9005" ""

mkdir -p "${JAVA_DIR}/controller" "${JAVA_DIR}/service" "${JAVA_DIR}/mapper" "${JAVA_DIR}/entity" "${JAVA_DIR}/service/impl"

# Entity
cat > "${JAVA_DIR}/entity/AgtAgent.java" <<'EOF'
package com.agent.platform.agent.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("agt_agent")
public class AgtAgent {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private String code;
    private String name;
    private String description;
    private String avatar;
    private String systemPrompt;
    private String modelCode;
    private Long knowledgeBaseId;
    private String tools;
    private String status;     // DRAFT / PUBLISHED / OFFLINE
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
    private Integer deleted;
}
EOF
log_ok "已写入 AgtAgent.java"

# Mapper / Service
cat > "${JAVA_DIR}/mapper/AgtAgentMapper.java" <<'EOF'
package com.agent.platform.agent.mapper;

import com.agent.platform.agent.entity.AgtAgent;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface AgtAgentMapper extends BaseMapper<AgtAgent> {}
EOF
cat > "${JAVA_DIR}/service/AgtAgentService.java" <<'EOF'
package com.agent.platform.agent.service;

import com.agent.platform.agent.entity.AgtAgent;
import com.baomidou.mybatisplus.extension.service.IService;

public interface AgtAgentService extends IService<AgtAgent> {}
EOF
cat > "${JAVA_DIR}/service/impl/AgtAgentServiceImpl.java" <<'EOF'
package com.agent.platform.agent.service.impl;

import com.agent.platform.agent.entity.AgtAgent;
import com.agent.platform.agent.mapper.AgtAgentMapper;
import com.agent.platform.agent.service.AgtAgentService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;

@Service
public class AgtAgentServiceImpl extends ServiceImpl<AgtAgentMapper, AgtAgent> implements AgtAgentService {}
EOF
log_ok "已写入 Mapper / Service / Impl"

# Controller
cat > "${JAVA_DIR}/controller/AgtAgentController.java" <<'EOF'
package com.agent.platform.agent.controller;

import com.agent.platform.agent.entity.AgtAgent;
import com.agent.platform.agent.service.AgtAgentService;
import com.agent.platform.common.R;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/agent")
public class AgtAgentController {
    private final AgtAgentService service;
    public AgtAgentController(AgtAgentService service) { this.service = service; }

    @GetMapping("/list")
    public R<List<AgtAgent>> list() { return R.ok(service.list()); }

    @GetMapping("/{id}")
    public R<AgtAgent> get(@PathVariable Long id) { return R.ok(service.getById(id)); }

    @PostMapping
    public R<Boolean> create(@RequestBody AgtAgent agent) { return R.ok(service.save(agent)); }

    @PutMapping
    public R<Boolean> update(@RequestBody AgtAgent agent) { return R.ok(service.updateById(agent)); }

    @DeleteMapping("/{id}")
    public R<Boolean> delete(@PathVariable Long id) { return R.ok(service.removeById(id)); }

    @PostMapping("/{id}/publish")
    public R<Boolean> publish(@PathVariable Long id) {
        AgtAgent a = service.getById(id);
        if (a == null) return R.fail(404, "agent not found");
        a.setStatus("PUBLISHED");
        return R.ok(service.updateById(a));
    }
}
EOF
log_ok "已写入 AgtAgentController.java"

write_readme "${MODULE}" "智能体管理：Agent CRUD / 版本 / 发布"

finish_gen "${MODULE}" "9005"
