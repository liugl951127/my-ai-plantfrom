#!/usr/bin/env bash
# gen-tool.sh — 生成 agent-tool 模块（工具插件：函数调用 / 工具市场）
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

init_paths "agent-tool"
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
write_pom_xml "${MODULE}" "工具插件：函数调用 / 工具市场" "${DEPENDENCIES}"

write_application_class "${MODULE}" "ToolApplication"
write_application_yml "${MODULE}" "9009" ""

mkdir -p "${JAVA_DIR}/controller" "${JAVA_DIR}/service" "${JAVA_DIR}/service/impl" "${JAVA_DIR}/mapper" "${JAVA_DIR}/entity" "${JAVA_DIR}/executor"

# Entity
cat > "${JAVA_DIR}/entity/ToolPlugin.java" <<'EOF'
package com.agent.platform.tool.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("tool_plugin")
public class ToolPlugin {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private String code;
    private String name;
    private String description;
    private String schema;      // JSON Schema of args
    private String impl;        // class name / http url
    private String type;        // JAVA / HTTP / SCRIPT
    private Integer status;
    private LocalDateTime createTime;
    private Integer deleted;
}
EOF
log_ok "已写入 ToolPlugin.java"

# Executor interface
cat > "${JAVA_DIR}/executor/ToolExecutor.java" <<'EOF'
package com.agent.platform.tool.executor;

import java.util.Map;

public interface ToolExecutor {
    String type();
    Object invoke(String impl, String argsJson, Map<String, Object> ctx) throws Exception;
}
EOF
log_ok "已写入 ToolExecutor.java"

# Java executor
cat > "${JAVA_DIR}/executor/JavaToolExecutor.java" <<'EOF'
package com.agent.platform.tool.executor;

import org.springframework.stereotype.Component;
import java.util.Map;

@Component
public class JavaToolExecutor implements ToolExecutor {
    @Override public String type() { return "JAVA"; }
    @Override
    public Object invoke(String impl, String argsJson, Map<String, Object> ctx) {
        // TODO: 反射调用
        return "[stub java tool] " + impl + " args=" + argsJson;
    }
}
EOF
log_ok "已写入 JavaToolExecutor.java"

# HTTP executor
cat > "${JAVA_DIR}/executor/HttpToolExecutor.java" <<'EOF'
package com.agent.platform.tool.executor;

import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import java.util.Map;

@Component
public class HttpToolExecutor implements ToolExecutor {
    @Override public String type() { return "HTTP"; }
    @Override
    public Object invoke(String impl, String argsJson, Map<String, Object> ctx) {
        // TODO: POST impl with argsJson
        return "[stub http tool] " + impl;
    }
}
EOF
log_ok "已写入 HttpToolExecutor.java"

# Service / Mapper / Controller
cat > "${JAVA_DIR}/mapper/ToolPluginMapper.java" <<'EOF'
package com.agent.platform.tool.mapper;
import com.agent.platform.tool.entity.ToolPlugin;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Mapper;
@Mapper
public interface ToolPluginMapper extends BaseMapper<ToolPlugin> {}
EOF
cat > "${JAVA_DIR}/service/ToolPluginService.java" <<'EOF'
package com.agent.platform.tool.service;
import com.agent.platform.tool.entity.ToolPlugin;
import com.baomidou.mybatisplus.extension.service.IService;
public interface ToolPluginService extends IService<ToolPlugin> {}
EOF
cat > "${JAVA_DIR}/service/impl/ToolPluginServiceImpl.java" <<'EOF'
package com.agent.platform.tool.service.impl;
import com.agent.platform.tool.entity.ToolPlugin;
import com.agent.platform.tool.mapper.ToolPluginMapper;
import com.agent.platform.tool.service.ToolPluginService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;
@Service
public class ToolPluginServiceImpl extends ServiceImpl<ToolPluginMapper, ToolPlugin> implements ToolPluginService {}
EOF
log_ok "已写入 Mapper / Service / Impl"

cat > "${JAVA_DIR}/controller/ToolController.java" <<'EOF'
package com.agent.platform.tool.controller;

import com.agent.platform.common.R;
import com.agent.platform.tool.entity.ToolPlugin;
import com.agent.platform.tool.executor.ToolExecutor;
import com.agent.platform.tool.service.ToolPluginService;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/tool")
public class ToolController {
    private final ToolPluginService service;
    private final List<ToolExecutor> executors;

    public ToolController(ToolPluginService service, List<ToolExecutor> executors) {
        this.service = service; this.executors = executors;
    }

    @GetMapping("/list") public R<List<ToolPlugin>> list() { return R.ok(service.list()); }
    @PostMapping public R<ToolPlugin> save(@RequestBody ToolPlugin p) { service.save(p); return R.ok(p); }
    @DeleteMapping("/{id}") public R<Boolean> delete(@PathVariable Long id) { return R.ok(service.removeById(id)); }

    @PostMapping("/{id}/invoke")
    public R<Object> invoke(@PathVariable Long id, @RequestBody Map<String, Object> body) {
        ToolPlugin p = service.getById(id);
        if (p == null) return R.fail(404, "tool not found");
        return executors.stream()
                .filter(e -> e.type().equalsIgnoreCase(p.getType()))
                .findFirst()
                .map(e -> { try { return R.ok(e.invoke(p.getImpl(), (String) body.getOrDefault("args", "{}"), body)); } catch (Exception ex) { return R.fail(ex.getMessage()); } })
                .orElse(R.fail("no executor for type " + p.getType()));
    }
}
EOF
log_ok "已写入 ToolController.java"

write_readme "${MODULE}" "工具插件：函数调用 / 工具市场"

finish_gen "${MODULE}" "9009"
