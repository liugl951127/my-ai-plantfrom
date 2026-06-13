#!/usr/bin/env bash
# gen-conversation.sh — 生成 agent-conversation 模块（对话服务：会话/消息/记忆）
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

init_paths "agent-conversation"
log_step "生成 ${MODULE}"

ensure_dirs

DEPENDENCIES='        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-webflux</artifactId>
        </dependency>
        <dependency>
            <groupId>com.baomidou</groupId>
            <artifactId>mybatis-plus-spring-boot3-starter</artifactId>
        </dependency>
        <dependency>
            <groupId>com.mysql</groupId>
            <artifactId>mysql-connector-j</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-redis</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-alibaba-nacos-discovery</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.cloud</groupId>
            <artifactId>spring-cloud-starter-openfeign</artifactId>
        </dependency>
        <dependency>
            <groupId>org.redisson</groupId>
            <artifactId>redisson-spring-boot-starter</artifactId>
        </dependency>
        <dependency>
            <groupId>org.projectlombok</groupId>
            <artifactId>lombok</artifactId>
            <optional>true</optional>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>
        <dependency>
            <groupId>io.projectreactor</groupId>
            <artifactId>reactor-test</artifactId>
            <scope>test</scope>
        </dependency>'
write_pom_xml "${MODULE}" "对话服务：会话 / 消息 / 记忆" "${DEPENDENCIES}"

write_application_class "${MODULE}" "ConversationApplication"
write_application_yml "${MODULE}" "9006" ""

mkdir -p "${JAVA_DIR}/controller" "${JAVA_DIR}/service" "${JAVA_DIR}/service/impl" "${JAVA_DIR}/mapper" "${JAVA_DIR}/entity"

# Entity
cat > "${JAVA_DIR}/entity/AgtConversation.java" <<'EOF'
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
EOF
log_ok "已写入 AgtConversation.java"

cat > "${JAVA_DIR}/entity/AgtMessage.java" <<'EOF'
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
EOF
log_ok "已写入 AgtMessage.java"

# Mapper / Service
cat > "${JAVA_DIR}/mapper/AgtConversationMapper.java" <<'EOF'
package com.agent.platform.conversation.mapper;

import com.agent.platform.conversation.entity.AgtConversation;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Mapper;
@Mapper
public interface AgtConversationMapper extends BaseMapper<AgtConversation> {}
EOF
cat > "${JAVA_DIR}/mapper/AgtMessageMapper.java" <<'EOF'
package com.agent.platform.conversation.mapper;

import com.agent.platform.conversation.entity.AgtMessage;
import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import org.apache.ibatis.annotations.Mapper;
@Mapper
public interface AgtMessageMapper extends BaseMapper<AgtMessage> {}
EOF
cat > "${JAVA_DIR}/service/AgtConversationService.java" <<'EOF'
package com.agent.platform.conversation.service;

import com.agent.platform.conversation.entity.AgtConversation;
import com.baomidou.mybatisplus.extension.service.IService;
public interface AgtConversationService extends IService<AgtConversation> {}
EOF
cat > "${JAVA_DIR}/service/AgtMessageService.java" <<'EOF'
package com.agent.platform.conversation.service;

import com.agent.platform.conversation.entity.AgtMessage;
import com.baomidou.mybatisplus.extension.service.IService;
public interface AgtMessageService extends IService<AgtMessage> {}
EOF
cat > "${JAVA_DIR}/service/impl/AgtConversationServiceImpl.java" <<'EOF'
package com.agent.platform.conversation.service.impl;

import com.agent.platform.conversation.entity.AgtConversation;
import com.agent.platform.conversation.mapper.AgtConversationMapper;
import com.agent.platform.conversation.service.AgtConversationService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;
@Service
public class AgtConversationServiceImpl extends ServiceImpl<AgtConversationMapper, AgtConversation> implements AgtConversationService {}
EOF
cat > "${JAVA_DIR}/service/impl/AgtMessageServiceImpl.java" <<'EOF'
package com.agent.platform.conversation.service.impl;

import com.agent.platform.conversation.entity.AgtMessage;
import com.agent.platform.conversation.mapper.AgtMessageMapper;
import com.agent.platform.conversation.service.AgtMessageService;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import org.springframework.stereotype.Service;
@Service
public class AgtMessageServiceImpl extends ServiceImpl<AgtMessageMapper, AgtMessage> implements AgtMessageService {}
EOF
log_ok "已写入 Mapper / Service / Impl"

# Controller (with SSE)
cat > "${JAVA_DIR}/controller/ConversationController.java" <<'EOF'
package com.agent.platform.conversation.controller;

import com.agent.platform.common.R;
import com.agent.platform.conversation.entity.AgtConversation;
import com.agent.platform.conversation.entity.AgtMessage;
import com.agent.platform.conversation.service.AgtConversationService;
import com.agent.platform.conversation.service.AgtMessageService;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;
import reactor.core.publisher.Flux;
import java.io.IOException;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/conversation")
public class ConversationController {
    private final AgtConversationService convService;
    private final AgtMessageService msgService;

    public ConversationController(AgtConversationService convService, AgtMessageService msgService) {
        this.convService = convService;
        this.msgService = msgService;
    }

    @GetMapping("/list")
    public R<List<AgtConversation>> list() { return R.ok(convService.list()); }

    @PostMapping
    public R<AgtConversation> create(@RequestBody AgtConversation c) { convService.save(c); return R.ok(c); }

    @DeleteMapping("/{id}")
    public R<Boolean> delete(@PathVariable Long id) { return R.ok(convService.removeById(id)); }

    @GetMapping("/{id}/messages")
    public R<List<AgtMessage>> messages(@PathVariable Long id) {
        return R.ok(msgService.lambdaQuery().eq(AgtMessage::getConversationId, id).list());
    }

    @PostMapping("/{id}/message")
    public R<AgtMessage> sendMessage(@PathVariable Long id, @RequestBody Map<String, String> body) {
        AgtMessage m = new AgtMessage();
        m.setConversationId(id);
        m.setRole("user");
        m.setContent(body.getOrDefault("content", ""));
        msgService.save(m);
        // TODO: 调 agent-core 生成回复
        AgtMessage reply = new AgtMessage();
        reply.setConversationId(id);
        reply.setRole("assistant");
        reply.setContent("[stub reply] " + m.getContent());
        msgService.save(reply);
        return R.ok(reply);
    }

    @GetMapping(value = "/{id}/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    public SseEmitter stream(@PathVariable Long id) {
        SseEmitter emitter = new SseEmitter(0L);
        try {
            emitter.send(SseEmitter.event().data("[stub] hello from conversation " + id));
            emitter.complete();
        } catch (IOException e) {
            emitter.completeWithError(e);
        }
        return emitter;
    }
}
EOF
log_ok "已写入 ConversationController.java"

write_readme "${MODULE}" "对话服务：会话 / 消息 / 记忆 / SSE 流式"

finish_gen "${MODULE}" "9006"
