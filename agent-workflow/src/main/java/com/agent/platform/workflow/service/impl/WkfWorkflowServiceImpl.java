package com.agent.platform.workflow.service.impl;
import com.agent.platform.workflow.entity.WkfWorkflow;
import com.agent.platform.workflow.mapper.WkfWorkflowMapper;
import com.agent.platform.workflow.service.WkfWorkflowService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;
@Service
public class WkfWorkflowServiceImpl extends ServiceImpl<WkfWorkflowMapper, WkfWorkflow> implements WkfWorkflowService {}
