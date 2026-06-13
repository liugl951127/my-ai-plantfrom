package com.agent.platform.model;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.client.discovery.EnableDiscoveryClient;
import org.springframework.cloud.openfeign.EnableFeignClients;

/**
 * agent-model 启动类。
 */
@SpringBootApplication(scanBasePackages = {"com.agent.platform.model", "com.agent.platform.common"})
@EnableDiscoveryClient
@EnableFeignClients(basePackages = "com.agent.platform")
@MapperScan(basePackages = "com.agent.platform.model.mapper")
public class ModelApplication {
    public static void main(String[] args) {
        SpringApplication.run(ModelApplication.class, args);
    }
}
