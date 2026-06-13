package com.agent.platform.gateway.controller;

import com.agent.platform.common.R;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 网关健康检查
 */
@RestController
@RequestMapping("/gateway")
public class GatewayController {

    @GetMapping("/hello")
    public R<String> hello() {
        return R.ok("Hello from agent-gateway");
    }
}
