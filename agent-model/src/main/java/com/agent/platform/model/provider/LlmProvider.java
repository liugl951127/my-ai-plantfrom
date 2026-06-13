package com.agent.platform.model.provider;

import reactor.core.publisher.Flux;
import java.util.Map;

/**
 * LLM 提供商 SPI。
 */
public interface LlmProvider {
    String name();
    Flux<String> chatStream(String model, java.util.List<Map<String, String>> messages, Map<String, Object> options);
    String chat(String model, java.util.List<Map<String, String>> messages, Map<String, Object> options);
}
