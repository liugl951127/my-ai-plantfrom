package com.agent.platform.workflow.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("wkf_workflow")
public class WkfWorkflow {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private String name;
    private String description;
    private String dagJson;        // 节点 + 边的 JSON
    private String status;         // DRAFT / ONLINE / OFFLINE
    private Long version;
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
    private Integer deleted;
}
