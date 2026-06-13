package com.agent.platform.agent.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("agt_agent")
public class AgtAgent {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private String code;
    private String name;
    private String description;
    private String avatar;
    private String systemPrompt;
    private String modelCode;
    private Long knowledgeBaseId;
    private String tools;
    private String status;     // DRAFT / PUBLISHED / OFFLINE
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
    private Integer deleted;
}
