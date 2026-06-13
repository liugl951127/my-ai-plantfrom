package com.agent.platform.system.service;

import com.agent.platform.system.entity.SysRole;

import java.util.List;

public interface RoleService {

    List<SysRole> listAll();

    Long create(SysRole role);

    void update(SysRole role);

    void delete(Long id);
}
