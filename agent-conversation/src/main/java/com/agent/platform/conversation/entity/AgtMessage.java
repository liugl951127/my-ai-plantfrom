package com.agent.platform.conversation.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import java.time.LocalDateTime;

@Data
@TableName("agt_message")
public class AgtMessage {
    @TableId(type = IdType.ASSIGN_ID)
    private Long id;
    private Long conversationId;
    private String role;       // user / assistant / system / tool
    private String content;
    private String toolCallId;
    private Long tokens;
    private LocalDateTime createTime;
    private Integer deleted;
}
