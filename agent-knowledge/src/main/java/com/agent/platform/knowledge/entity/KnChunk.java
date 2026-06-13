package com.agent.platform.knowledge.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

@Data
@TableName("kn_chunk")
public class KnChunk {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private Long documentId;
    private Integer seq;
    private String text;
    private String vectorId;   // ES doc id
}
