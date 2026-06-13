package com.agent.platform.system.controller;

import com.agent.platform.common.base.BaseController;
import com.agent.platform.common.base.PageRequest;
import com.agent.platform.common.result.R;
import com.agent.platform.system.entity.SysUser;
import com.agent.platform.system.service.UserService;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 用户管理 Controller。
 */
@Tag(name = "用户管理")
@RestController
@RequestMapping("/system/user")
@RequiredArgsConstructor
public class UserController extends BaseController {

    private final UserService userService;

    @Operation(summary = "分页查询")
    @GetMapping("/page")
    public R<Page<SysUser>> page(PageRequest page, @RequestParam(required = false) String keyword) {
        return R.ok(userService.page(page.getCurrent(), page.getSize(), keyword));
    }

    @Operation(summary = "获取详情")
    @GetMapping("/{id}")
    public R<SysUser> get(@PathVariable Long id) {
        return R.ok(userService.getById(id));
    }

    @Operation(summary = "新建用户")
    @PostMapping
    public R<Long> create(@RequestBody SysUser user) {
        return R.ok(userService.create(user));
    }

    @Operation(summary = "更新用户")
    @PutMapping
    public R<Void> update(@RequestBody SysUser user) {
        userService.update(user);
        return R.ok();
    }

    @Operation(summary = "删除用户")
    @DeleteMapping("/{id}")
    public R<Void> delete(@PathVariable Long id) {
        userService.delete(id);
        return R.ok();
    }

    @Operation(summary = "重置密码")
    @PostMapping("/{id}/reset-password")
    public R<Void> resetPassword(@PathVariable Long id, @RequestParam String newPassword) {
        userService.resetPassword(id, newPassword);
        return R.ok();
    }

    @Operation(summary = "分配角色")
    @PostMapping("/{id}/roles")
    public R<Void> assignRoles(@PathVariable Long id, @RequestBody List<Long> roleIds) {
        userService.assignRoles(id, roleIds);
        return R.ok();
    }
}
