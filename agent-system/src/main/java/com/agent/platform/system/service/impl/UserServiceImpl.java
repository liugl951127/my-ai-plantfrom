package com.agent.platform.system.service.impl;

import com.agent.platform.common.exception.BusinessException;
import com.agent.platform.system.entity.SysUser;
import com.agent.platform.system.mapper.SysUserMapper;
import com.agent.platform.system.service.UserService;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class UserServiceImpl implements UserService {

    private final SysUserMapper userMapper;

    @Autowired(required = false)
    private PasswordEncoder passwordEncoder;

    @Override
    public Page<SysUser> page(long current, long size, String keyword) {
        LambdaQueryWrapper<SysUser> qw = new LambdaQueryWrapper<>();
        if (keyword != null && !keyword.isBlank()) {
            qw.like(SysUser::getUsername, keyword)
                    .or().like(SysUser::getNickname, keyword)
                    .or().like(SysUser::getEmail, keyword);
        }
        qw.orderByDesc(SysUser::getCreateTime);
        return userMapper.selectPage(new Page<>(current, size), qw);
    }

    @Override
    public SysUser getById(Long id) {
        SysUser u = userMapper.selectById(id);
        if (u == null) {
            throw new BusinessException("用户不存在");
        }
        return u;
    }

    @Override
    @Transactional
    public Long create(SysUser user) {
        if (userMapper.selectCount(new LambdaQueryWrapper<SysUser>().eq(SysUser::getUsername, user.getUsername())) > 0) {
            throw new BusinessException("用户名已存在");
        }
        user.setPassword(hashPassword(user.getPassword()));
        user.setCreateTime(LocalDateTime.now());
        userMapper.insert(user);
        return user.getId();
    }

    @Override
    @Transactional
    public void update(SysUser user) {
        user.setPassword(null);
        user.setUpdateTime(LocalDateTime.now());
        userMapper.updateById(user);
    }

    @Override
    public void delete(Long id) {
        userMapper.deleteById(id);
    }

    @Override
    public void resetPassword(Long id, String newPassword) {
        SysUser u = new SysUser();
        u.setId(id);
        u.setPassword(hashPassword(newPassword));
        u.setUpdateTime(LocalDateTime.now());
        userMapper.updateById(u);
    }

    @Override
    public void assignRoles(Long userId, List<Long> roleIds) {
        // TODO 写 sys_user_role 中间表
    }

    private String hashPassword(String raw) {
        if (passwordEncoder != null) {
            return passwordEncoder.encode(raw);
        }
        return "{noop}" + raw;
    }
}
