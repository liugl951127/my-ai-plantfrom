package com.agent.platform.common;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import java.io.Serializable;

/**
 * 统一响应包装。
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class R<T> implements Serializable {
    private int code;
    private String message;
    private T data;
    private long timestamp = System.currentTimeMillis();

    public static <T> R<T> ok() { return new R<>(0, "success", null, System.currentTimeMillis()); }
    public static <T> R<T> ok(T data) { return new R<>(0, "success", data, System.currentTimeMillis()); }
    public static <T> R<T> ok(String msg, T data) { return new R<>(0, msg, data, System.currentTimeMillis()); }

    public static <T> R<T> fail(int code, String msg) { return new R<>(code, msg, null, System.currentTimeMillis()); }
    public static <T> R<T> fail(String msg) { return new R<>(500, msg, null, System.currentTimeMillis()); }
}
