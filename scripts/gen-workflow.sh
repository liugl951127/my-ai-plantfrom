#!/usr/bin/env bash
# gen-workflow.sh — 生成 agent-workflow 模块（DAG 工作流引擎）
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

init_paths "agent-workflow"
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
            <groupId>cn.hutool</groupId>
            <artifactId>hutool-all</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>'
write_pom_xml "${MODULE}" "工作流引擎：DAG / 节点 / 执行" "${DEPENDENCIES}"

write_application_class "${MODULE}" "WorkflowApplication"
write_application_yml "${MODULE}" "9007" ""

mkdir -p "${JAVA_DIR}/controller" "${JAVA_DIR}/engine" "${JAVA_DIR}/entity" "${JAVA_DIR}/service" "${JAVA_DIR}/service/impl" "${JAVA_DIR}/mapper"

# Entity
cat > "${JAVA_DIR}/entity/WkfWorkflow.java" <<'EOF'
package com.agent.platform.workflow.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("wkf_workflow")
public class WkfWorkflow {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private String name;
    private String description;
    private String dagJson;        // 节点 + 边的 JSON
    private String status;         // DRAFT / ONLINE / OFFLINE
    private Long version;
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
    private Integer deleted;
}
EOF
log_ok "已写入 WkfWorkflow.java"

cat > "${JAVA_DIR}/entity/WkfExecution.java" <<'EOF'
package com.agent.platform.workflow.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("wkf_execution")
public class WkfExecution {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private Long workflowId;
    private String status;       // PENDING / RUNNING / SUCCESS / FAILED
    private String contextJson;
    private LocalDateTime startTime;
    private LocalDateTime endTime;
}
EOF
log_ok "已写入 WkfExecution.java"

# 调度器
cat > "${JAVA_DIR}/engine/DagScheduler.java" <<'EOF'
package com.agent.platform.workflow.engine;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.stereotype.Component;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

/**
 * 简单 DAG 调度器骨架：
 * 1) 解析 dagJson (nodes, edges)
 * 2) 拓扑排序
 * 3) 按顺序执行每个节点 (此处仅占位)
 */
@Component
public class DagScheduler {
    private final ObjectMapper mapper = new ObjectMapper();
    private final Map<Long, String> status = new ConcurrentHashMap<>();

    public List<Long> topoSort(String dagJson) throws Exception {
        JsonNode root = mapper.readTree(dagJson);
        Map<Long, List<Long>> graph = new HashMap<>();
        Map<Long, Integer> indeg = new HashMap<>();
        for (JsonNode n : root.path("nodes")) {
            Long id = n.path("id").asLong();
            graph.put(id, new ArrayList<>());
            indeg.put(id, 0);
        }
        for (JsonNode e : root.path("edges")) {
            Long from = e.path("from").asLong();
            Long to = e.path("to").asLong();
            graph.get(from).add(to);
            indeg.merge(to, 1, Integer::sum);
        }
        Deque<Long> q = new ArrayDeque<>();
        indeg.forEach((k, v) -> { if (v == 0) q.add(k); });
        List<Long> order = new ArrayList<>();
        while (!q.isEmpty()) {
            Long u = q.poll();
            order.add(u);
            for (Long v : graph.get(u)) {
                if (indeg.merge(v, -1, Integer::sum) == 0) q.add(v);
            }
        }
        return order;
    }
}
EOF
log_ok "已写入 DagScheduler.java"

# Controller
cat > "${JAVA_DIR}/controller/WorkflowController.java" <<'EOF'
package com.agent.platform.workflow.controller;

import com.agent.platform.common.R;
import com.agent.platform.workflow.engine.DagScheduler;
import com.agent.platform.workflow.entity.WkfWorkflow;
import com.agent.platform.workflow.service.WkfWorkflowService;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/workflow")
public class WorkflowController {
    private final WkfWorkflowService service;
    private final DagScheduler scheduler;
    public WorkflowController(WkfWorkflowService service, DagScheduler scheduler) {
        this.service = service; this.scheduler = scheduler;
    }

    @GetMapping("/list") public R<List<WkfWorkflow>> list() { return R.ok(service.list()); }
    @PostMapping public R<WkfWorkflow> save(@RequestBody WkfWorkflow w) { service.save(w); return R.ok(w); }
    @DeleteMapping("/{id}") public R<Boolean> delete(@PathVariable Long id) { return R.ok(service.removeById(id)); }

    @PostMapping("/{id}/run")
    public R<Object> run(@PathVariable Long id, @RequestBody Map<String, Object> input) {
        WkfWorkflow w = service.getById(id);
        if (w == null) return R.fail(404, "workflow not found");
        try {
            return R.ok(Map.of("executionId", System.currentTimeMillis(), "order", scheduler.topoSort(w.getDagJson())));
        } catch (Exception e) {
            return R.fail("topo sort failed: " + e.getMessage());
        }
    }
}
EOF
log_ok "已写入 WorkflowController.java"

# Service / Mapper 简写
cat > "${JAVA_DIR}/mapper/WkfWorkflowMapper.java" <<'EOF'
package com.agent.platform.workflow.mapper;

import com.agent.platform.workflow.entity.WkfWorkflow;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Mapper;
@Mapper
public interface WkfWorkflowMapper extends BaseMapper<WkfWorkflow> {}
EOF
cat > "${JAVA_DIR}/service/WkfWorkflowService.java" <<'EOF'
package com.agent.platform.workflow.service;
import com.agent.platform.workflow.entity.WkfWorkflow;
import com.baomidou.mybatisplus.extension.service.IService;
public interface WkfWorkflowService extends IService<WkfWorkflow> {}
EOF
cat > "${JAVA_DIR}/service/impl/WkfWorkflowServiceImpl.java" <<'EOF'
package com.agent.platform.workflow.service.impl;
import com.agent.platform.workflow.entity.WkfWorkflow;
import com.agent.platform.workflow.mapper.WkfWorkflowMapper;
import com.agent.platform.workflow.service.WkfWorkflowService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;
@Service
public class WkfWorkflowServiceImpl extends ServiceImpl<WkfWorkflowMapper, WkfWorkflow> implements WkfWorkflowService {}
EOF
log_ok "已写入 Mapper / Service / Impl"

write_readme "${MODULE}" "工作流引擎：DAG / 节点 / 调度 / 执行"

finish_gen "${MODULE}" "9007"
