package com.agent.platform.tool.executor;

import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import java.util.Map;

@Component
public class HttpToolExecutor implements ToolExecutor {
    @Override public String type() { return "HTTP"; }
    @Override
    public Object invoke(String impl, String argsJson, Map<String, Object> ctx) {
        // TODO: POST impl with argsJson
        return "[stub http tool] " + impl;
    }
}
