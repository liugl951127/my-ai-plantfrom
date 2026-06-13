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
