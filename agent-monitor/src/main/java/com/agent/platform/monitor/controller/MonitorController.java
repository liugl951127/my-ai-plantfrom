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
