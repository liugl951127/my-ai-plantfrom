package com.agent.platform.monitor.service.impl;
import com.agent.platform.monitor.entity.MonitorAuditLog;
import com.agent.platform.monitor.mapper.MonitorAuditLogMapper;
import com.agent.platform.monitor.service.MonitorAuditLogService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;
@Service
public class MonitorAuditLogServiceImpl extends ServiceImpl<MonitorAuditLogMapper, MonitorAuditLog> implements MonitorAuditLogService {}
