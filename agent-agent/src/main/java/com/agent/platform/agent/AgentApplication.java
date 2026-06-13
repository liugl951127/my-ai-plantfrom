package com.agent.platform.agent;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.client.discovery.EnableDiscoveryClient;
import org.springframework.cloud.openfeign.EnableFeignClients;

/**
 * agent-agent 启动类。
 */
@SpringBootApplication(scanBasePackages = {"com.agent.platform.agent", "com.agent.platform.common"})
@EnableDiscoveryClient
@EnableFeignClients(basePackages = "com.agent.platform")
@MapperScan(basePackages = "com.agent.platform.agent.mapper")
public class AgentApplication {
    public static void main(String[] args) {
        SpringApplication.run(AgentApplication.class, args);
    }
}
