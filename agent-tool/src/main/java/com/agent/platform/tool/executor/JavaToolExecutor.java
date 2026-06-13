package com.agent.platform.tool.executor;

import org.springframework.stereotype.Component;
import java.util.Map;

@Component
public class JavaToolExecutor implements ToolExecutor {
    @Override public String type() { return "JAVA"; }
    @Override
    public Object invoke(String impl, String argsJson, Map<String, Object> ctx) {
        // TODO: 反射调用
        return "[stub java tool] " + impl + " args=" + argsJson;
    }
}
