package com.agent.platform.system.service;

import com.agent.platform.system.entity.SysUser;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;

/**
 * 用户服务接口。
 */
public interface UserService {

    Page<SysUser> page(long current, long size, String keyword);

    SysUser getById(Long id);

    Long create(SysUser user);

    void update(SysUser user);

    void delete(Long id);

    void resetPassword(Long id, String newPassword);

    void assignRoles(Long userId, java.util.List<Long> roleIds);
}
