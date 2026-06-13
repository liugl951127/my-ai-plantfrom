#!/usr/bin/env bash
# gen-monitor.sh — 生成 agent-monitor 模块（监控 / 审计 / 日志）
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

init_paths "agent-monitor"
log_step "生成 ${MODULE}"

ensure_dirs

DEPENDENCIES='        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-actuator</artifactId>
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
            <groupId>io.micrometer</groupId>
            <artifactId>micrometer-registry-prometheus</artifactId>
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
write_pom_xml "${MODULE}" "监控 / 审计 / 日志服务" "${DEPENDENCIES}"

write_application_class "${MODULE}" "MonitorApplication"
write_application_yml "${MODULE}" "9011" "management:
  endpoints:
    web:
      exposure:
        include: '*'
  endpoint:
    health:
      show-details: always
  metrics:
    tags:
      application: \${spring.application.name}
"

mkdir -p "${JAVA_DIR}/controller" "${JAVA_DIR}/service" "${JAVA_DIR}/service/impl" "${JAVA_DIR}/mapper" "${JAVA_DIR}/entity" "${JAVA_DIR}/aspect"

# 审计 Entity
cat > "${JAVA_DIR}/entity/MonitorAuditLog.java" <<'EOF'
package com.agent.platform.monitor.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("monitor_audit_log")
public class MonitorAuditLog {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private Long userId;
    private String action;
    private String resource;
    private String ip;
    private String userAgent;
    private String detail;
    private LocalDateTime createTime;
}
EOF
log_ok "已写入 MonitorAuditLog.java"

# 审计切面
cat > "${JAVA_DIR}/aspect/AuditAspect.java" <<'EOF'
package com.agent.platform.monitor.aspect;

import org.aspectj.lang.ProceedingJoinPoint;
import org.aspectj.lang.annotation.Around;
import org.aspectj.lang.annotation.Aspect;
import org.springframework.stereotype.Component;

/**
 * 审计切面骨架：拦截 @Audit 注解的方法。
 */
@Aspect
@Component
public class AuditAspect {
    @Around("@annotation(com.agent.platform.monitor.aspect.Audit)")
    public Object around(ProceedingJoinPoint pjp) throws Throwable {
        long start = System.currentTimeMillis();
        try {
            Object ret = pjp.proceed();
            // TODO: 写审计日志
            return ret;
        } catch (Throwable t) {
            // TODO: 写失败审计
            throw t;
        } finally {
            // System.out.println("audit took " + (System.currentTimeMillis() - start) + "ms");
        }
    }
}
EOF
cat > "${JAVA_DIR}/aspect/Audit.java" <<'EOF'
package com.agent.platform.monitor.aspect;

import java.lang.annotation.*;

@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
public @interface Audit {
    String action();
    String resource() default "";
}
EOF
log_ok "已写入 AuditAspect / Audit"

# Service / Mapper / Controller
cat > "${JAVA_DIR}/mapper/MonitorAuditLogMapper.java" <<'EOF'
package com.agent.platform.monitor.mapper;
import com.agent.platform.monitor.entity.MonitorAuditLog;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Mapper;
@Mapper
public interface MonitorAuditLogMapper extends BaseMapper<MonitorAuditLog> {}
EOF
cat > "${JAVA_DIR}/service/MonitorAuditLogService.java" <<'EOF'
package com.agent.platform.monitor.service;
import com.agent.platform.monitor.entity.MonitorAuditLog;
import com.baomidou.mybatisplus.extension.service.IService;
public interface MonitorAuditLogService extends IService<MonitorAuditLog> {}
EOF
cat > "${JAVA_DIR}/service/impl/MonitorAuditLogServiceImpl.java" <<'EOF'
package com.agent.platform.monitor.service.impl;
import com.agent.platform.monitor.entity.MonitorAuditLog;
import com.agent.platform.monitor.mapper.MonitorAuditLogMapper;
import com.agent.platform.monitor.service.MonitorAuditLogService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;
@Service
public class MonitorAuditLogServiceImpl extends ServiceImpl<MonitorAuditLogMapper, MonitorAuditLog> implements MonitorAuditLogService {}
EOF
log_ok "已写入 Mapper / Service / Impl"

cat > "${JAVA_DIR}/controller/MonitorController.java" <<'EOF'
package com.agent.platform.monitor.controller;

import com.agent.platform.common.R;
import com.agent.platform.monitor.entity.MonitorAuditLog;
import com.agent.platform.monitor.service.MonitorAuditLogService;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/monitor")
public class MonitorController {
    private final MonitorAuditLogService service;
    public MonitorController(MonitorAuditLogService service) { this.service = service; }

    @GetMapping("/audit/list") public R<List<MonitorAuditLog>> list() { return R.ok(service.list()); }

    @GetMapping("/stats/summary")
    public R<Map<String, Object>> summary() {
        return R.ok(Map.of("cpu", 0.1, "memory", 0.3, "qps", 12.34));
    }
}
EOF
log_ok "已写入 MonitorController.java"

write_readme "${MODULE}" "监控 / 审计 / 日志 (Actuator + Prometheus)"

finish_gen "${MODULE}" "9011"
