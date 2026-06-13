package com.agent.platform.system;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.client.discovery.EnableDiscoveryClient;
import org.springframework.cloud.openfeign.EnableFeignClients;

/**
 * agent-system 启动类。
 */
@SpringBootApplication(scanBasePackages = {"com.agent.platform.system", "com.agent.platform.common"})
@EnableDiscoveryClient
@EnableFeignClients(basePackages = "com.agent.platform")
@MapperScan(basePackages = "com.agent.platform.system.mapper")
public class SystemApplication {
    public static void main(String[] args) {
        SpringApplication.run(SystemApplication.class, args);
    }
}
