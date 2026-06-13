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
