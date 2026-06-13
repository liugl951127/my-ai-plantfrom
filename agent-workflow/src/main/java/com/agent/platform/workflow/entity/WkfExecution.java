package com.agent.platform.workflow.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("wkf_execution")
public class WkfExecution {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private Long workflowId;
    private String status;       // PENDING / RUNNING / SUCCESS / FAILED
    private String contextJson;
    private LocalDateTime startTime;
    private LocalDateTime endTime;
}
