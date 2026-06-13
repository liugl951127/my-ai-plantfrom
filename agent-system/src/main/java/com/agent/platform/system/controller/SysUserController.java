package com.agent.platform.system.controller;

import com.agent.platform.common.R;
import com.agent.platform.system.entity.SysUser;
import com.agent.platform.system.service.SysUserService;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/system/user")
public class SysUserController {
    private final SysUserService userService;
    public SysUserController(SysUserService userService) { this.userService = userService; }

    @GetMapping("/list")
    public R<List<SysUser>> list() { return R.ok(userService.list()); }

    @GetMapping("/{id}")
    public R<SysUser> get(@PathVariable Long id) { return R.ok(userService.getById(id)); }

    @PostMapping
    public R<Boolean> save(@RequestBody SysUser user) { return R.ok(userService.save(user)); }

    @PutMapping
    public R<Boolean> update(@RequestBody SysUser user) { return R.ok(userService.updateById(user)); }

    @DeleteMapping("/{id}")
    public R<Boolean> delete(@PathVariable Long id) { return R.ok(userService.removeById(id)); }
}
