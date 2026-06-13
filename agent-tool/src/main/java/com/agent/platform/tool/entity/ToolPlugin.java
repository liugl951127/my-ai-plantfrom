package com.agent.platform.tool.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("tool_plugin")
public class ToolPlugin {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private String code;
    private String name;
    private String description;
    private String schema;      // JSON Schema of args
    private String impl;        // class name / http url
    private String type;        // JAVA / HTTP / SCRIPT
    private Integer status;
    private LocalDateTime createTime;
    private Integer deleted;
}
