package com.agent.platform.common;

/**
 * 公共模块占位类。
 * 真正的 Spring Boot 启动类在其他业务模块。
 */
public final class CommonApplication {
    private CommonApplication() {}

    public static final String MODULE_NAME = "agent-common";
    public static final String VERSION = "1.0.0-SNAPSHOT";
}
