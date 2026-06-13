package com.agent.platform.auth;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.client.discovery.EnableDiscoveryClient;
import org.springframework.cloud.openfeign.EnableFeignClients;

/**
 * agent-auth 启动类。
 */
@SpringBootApplication(scanBasePackages = {"com.agent.platform.auth", "com.agent.platform.common"})
@EnableDiscoveryClient
@EnableFeignClients(basePackages = "com.agent.platform")
@MapperScan(basePackages = "com.agent.platform.auth.mapper")
public class AuthApplication {
    public static void main(String[] args) {
        SpringApplication.run(AuthApplication.class, args);
    }
}
