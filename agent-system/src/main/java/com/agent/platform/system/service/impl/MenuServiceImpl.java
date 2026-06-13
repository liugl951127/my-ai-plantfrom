package com.agent.platform.system.service.impl;

import com.agent.platform.system.entity.SysMenu;
import com.agent.platform.system.mapper.SysMenuMapper;
import com.agent.platform.system.service.MenuService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class MenuServiceImpl implements MenuService {

    private final SysMenuMapper menuMapper;

    @Override
    public List<SysMenu> tree() {
        List<SysMenu> all = menuMapper.selectList(null);
        Map<Long, List<SysMenu>> byParent = all.stream().collect(Collectors.groupingBy(SysMenu::getParentId));
        List<SysMenu> roots = new ArrayList<>();
        for (SysMenu m : all) {
            if (m.getParentId() == null || m.getParentId() == 0L) {
                fillChildren(m, byParent);
                roots.add(m);
            }
        }
        return roots;
    }

    private void fillChildren(SysMenu parent, Map<Long, List<SysMenu>> byParent) {
        List<SysMenu> children = byParent.getOrDefault(parent.getId(), new ArrayList<>());
        parent.setChildren(children);
        for (SysMenu c : children) {
            fillChildren(c, byParent);
        }
    }

    @Override
    public Long create(SysMenu menu) {
        menu.setCreateTime(LocalDateTime.now());
        menuMapper.insert(menu);
        return menu.getId();
    }

    @Override
    public void update(SysMenu menu) {
        menu.setUpdateTime(LocalDateTime.now());
        menuMapper.updateById(menu);
    }

    @Override
    public void delete(Long id) {
        menuMapper.deleteById(id);
    }
}
