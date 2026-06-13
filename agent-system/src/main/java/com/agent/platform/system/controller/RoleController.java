package com.agent.platform.system.controller;

import com.agent.platform.common.base.BaseController;
import com.agent.platform.common.result.R;
import com.agent.platform.system.entity.SysRole;
import com.agent.platform.system.service.RoleService;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@Tag(name = "角色管理")
@RestController
@RequestMapping("/system/role")
@RequiredArgsConstructor
public class RoleController extends BaseController {

    private final RoleService roleService;

    @GetMapping("/list")
    public R<List<SysRole>> list() {
        return R.ok(roleService.listAll());
    }

    @PostMapping
    public R<Long> create(@RequestBody SysRole role) {
        return R.ok(roleService.create(role));
    }

    @PutMapping
    public R<Void> update(@RequestBody SysRole role) {
        roleService.update(role);
        return R.ok();
    }

    @DeleteMapping("/{id}")
    public R<Void> delete(@PathVariable Long id) {
        roleService.delete(id);
        return R.ok();
    }
}
