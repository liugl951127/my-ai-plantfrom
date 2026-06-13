package com.agent.platform.tool.executor;

import java.util.Map;

public interface ToolExecutor {
    String type();
    Object invoke(String impl, String argsJson, Map<String, Object> ctx) throws Exception;
}
