package com.agent.platform.monitor.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("monitor_audit_log")
public class MonitorAuditLog {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private Long userId;
    private String action;
    private String resource;
    private String ip;
    private String userAgent;
    private String detail;
    private LocalDateTime createTime;
}
