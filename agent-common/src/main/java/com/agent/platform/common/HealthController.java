package com.agent.platform.common;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 健康检查。
 */
@RestController
@RequestMapping("/health")
public class HealthController {
    @GetMapping("/ping")
    public R<String> ping() {
        return R.ok("pong from " + CommonApplication.MODULE_NAME);
    }
}
