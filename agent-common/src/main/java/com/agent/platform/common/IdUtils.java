package com.agent.platform.common;

import java.util.UUID;

/**
 * ID 工具类。
 */
public final class IdUtils {
    private IdUtils() {}
    public static String uuid() { return UUID.randomUUID().toString().replace("-", ""); }
    public static String uuidWithPrefix(String prefix) { return prefix + "_" + uuid(); }
}
