package com.agent.platform.conversation.service.impl;

import com.agent.platform.conversation.entity.AgtConversation;
import com.agent.platform.conversation.mapper.AgtConversationMapper;
import com.agent.platform.conversation.service.AgtConversationService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;
@Service
public class AgtConversationServiceImpl extends ServiceImpl<AgtConversationMapper, AgtConversation> implements AgtConversationService {}
