#!/usr/bin/env bash
# gen-system.sh — 生成 agent-system 模块（系统管理：用户/角色/权限/组织/菜单）
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

init_paths "agent-system"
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
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-validation</artifactId>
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
write_pom_xml "${MODULE}" "系统管理：用户/角色/权限/组织/菜单 (RBAC)" "${DEPENDENCIES}"

write_application_class "${MODULE}" "SystemApplication"
write_application_yml "${MODULE}" "9003" ""

mkdir -p "${JAVA_DIR}/controller" "${JAVA_DIR}/service" "${JAVA_DIR}/mapper" "${JAVA_DIR}/entity"

# Entity
cat > "${JAVA_DIR}/entity/SysUser.java" <<'EOF'
package com.agent.platform.system.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("sys_user")
public class SysUser {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private String username;
    private String password;
    private String nickname;
    private String email;
    private String phone;
    private Long orgId;
    private Integer status;
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
    private Integer deleted;
}
EOF
log_ok "已写入 SysUser.java"

# Mapper
cat > "${JAVA_DIR}/mapper/SysUserMapper.java" <<'EOF'
package com.agent.platform.system.mapper;

import com.agent.platform.system.entity.SysUser;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Mapper;

@Mapper
public interface SysUserMapper extends BaseMapper<SysUser> {}
EOF
log_ok "已写入 SysUserMapper.java"

# Service
cat > "${JAVA_DIR}/service/SysUserService.java" <<'EOF'
package com.agent.platform.system.service;

import com.agent.platform.system.entity.SysUser;
import com.baomidou.mybatisplus.extension.service.IService;

public interface SysUserService extends IService<SysUser> {}
EOF
mkdir -p "${JAVA_DIR}/service/impl"
cat > "${JAVA_DIR}/service/impl/SysUserServiceImpl.java" <<'EOF'
package com.agent.platform.system.service.impl;

import com.agent.platform.system.entity.SysUser;
import com.agent.platform.system.mapper.SysUserMapper;
import com.agent.platform.system.service.SysUserService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;

@Service
public class SysUserServiceImpl extends ServiceImpl<SysUserMapper, SysUser> implements SysUserService {}
EOF
log_ok "已写入 SysUserService / Impl"

# Controller
cat > "${JAVA_DIR}/controller/SysUserController.java" <<'EOF'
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
EOF
log_ok "已写入 SysUserController.java"

write_readme "${MODULE}" "系统管理：用户/角色/权限/组织/菜单 (RBAC)"

finish_gen "${MODULE}" "9003"
