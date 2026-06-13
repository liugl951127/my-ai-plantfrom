package com.agent.platform.conversation.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("agt_conversation")
public class AgtConversation {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private String title;
    private Long userId;
    private Long agentId;
    private String status;
    private LocalDateTime createTime;
    private LocalDateTime updateTime;
    private Integer deleted;
}
