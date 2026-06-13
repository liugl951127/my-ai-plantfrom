package com.agent.platform.system.service.impl;

import com.agent.platform.system.entity.SysUser;
import com.agent.platform.system.mapper.SysUserMapper;
import com.agent.platform.system.service.SysUserService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;

@Service
public class SysUserServiceImpl extends ServiceImpl<SysUserMapper, SysUser> implements SysUserService {}
