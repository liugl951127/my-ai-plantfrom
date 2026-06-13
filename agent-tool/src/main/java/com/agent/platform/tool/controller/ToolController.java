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
