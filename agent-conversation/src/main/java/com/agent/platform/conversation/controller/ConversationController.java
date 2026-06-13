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
