package com.agent.platform.agent.service.impl;

import com.agent.platform.agent.entity.AgtAgent;
import com.agent.platform.agent.mapper.AgtAgentMapper;
import com.agent.platform.agent.service.AgtAgentService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;

@Service
public class AgtAgentServiceImpl extends ServiceImpl<AgtAgentMapper, AgtAgent> implements AgtAgentService {}
