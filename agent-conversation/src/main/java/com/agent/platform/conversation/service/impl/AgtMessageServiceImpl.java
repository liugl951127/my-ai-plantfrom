package com.agent.platform.conversation.service.impl;

import com.agent.platform.conversation.entity.AgtMessage;
import com.agent.platform.conversation.mapper.AgtMessageMapper;
import com.agent.platform.conversation.service.AgtMessageService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;
@Service
public class AgtMessageServiceImpl extends ServiceImpl<AgtMessageMapper, AgtMessage> implements AgtMessageService {}
