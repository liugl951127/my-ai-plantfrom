package com.agent.platform.system.service.impl;

import com.agent.platform.system.entity.SysRole;
import com.agent.platform.system.mapper.SysRoleMapper;
import com.agent.platform.system.service.RoleService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class RoleServiceImpl implements RoleService {

    private final SysRoleMapper roleMapper;

    @Override
    public List<SysRole> listAll() {
        return roleMapper.selectList(null);
    }

    @Override
    public Long create(SysRole role) {
        role.setCreateTime(LocalDateTime.now());
        roleMapper.insert(role);
        return role.getId();
    }

    @Override
    public void update(SysRole role) {
        role.setUpdateTime(LocalDateTime.now());
        roleMapper.updateById(role);
    }

    @Override
    public void delete(Long id) {
        roleMapper.deleteById(id);
    }
}
