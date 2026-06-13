package com.agent.platform.model.provider;

import org.springframework.stereotype.Component;
import reactor.core.publisher.Flux;
import java.util.List;
import java.util.Map;

/**
 * OpenAI / 兼容协议 Provider 骨架。
 */
@Component
public class OpenAiProvider implements LlmProvider {
    @Override public String name() { return "openai"; }
    @Override
    public Flux<String> chatStream(String model, List<Map<String, String>> messages, Map<String, Object> options) {
        return Flux.just("[stub stream] model=" + model);
    }
    @Override
    public String chat(String model, List<Map<String, String>> messages, Map<String, Object> options) {
        return "[stub reply] model=" + model;
    }
}
