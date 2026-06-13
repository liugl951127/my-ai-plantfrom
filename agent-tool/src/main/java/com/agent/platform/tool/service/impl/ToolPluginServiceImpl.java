package com.agent.platform.tool.service.impl;
import com.agent.platform.tool.entity.ToolPlugin;
import com.agent.platform.tool.mapper.ToolPluginMapper;
import com.agent.platform.tool.service.ToolPluginService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;
@Service
public class ToolPluginServiceImpl extends ServiceImpl<ToolPluginMapper, ToolPlugin> implements ToolPluginService {}
