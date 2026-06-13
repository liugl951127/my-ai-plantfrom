package com.agent.platform.file;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.client.discovery.EnableDiscoveryClient;
import org.springframework.cloud.openfeign.EnableFeignClients;

/**
 * agent-file 启动类。
 */
@SpringBootApplication(scanBasePackages = {"com.agent.platform.file", "com.agent.platform.common"})
@EnableDiscoveryClient
@EnableFeignClients(basePackages = "com.agent.platform")
@MapperScan(basePackages = "com.agent.platform.file.mapper")
public class FileApplication {
    public static void main(String[] args) {
        SpringApplication.run(FileApplication.class, args);
    }
}
