package com.agent.platform.system.service;

import com.agent.platform.system.entity.SysMenu;

import java.util.List;

public interface MenuService {

    List<SysMenu> tree();

    Long create(SysMenu menu);

    void update(SysMenu menu);

    void delete(Long id);
}
