package com.agent.platform.knowledge.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("kn_document")
public class KnDocument {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private Long knowledgeBaseId;
    private String title;
    private String source;
    private String content;
    private String status;     // PENDING / PARSED / EMBEDDED / FAILED
    private LocalDateTime createTime;
    private Integer deleted;
}
