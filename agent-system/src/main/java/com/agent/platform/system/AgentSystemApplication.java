package com.agent.platform.system;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.client.discovery.EnableDiscoveryClient;
import org.springframework.cloud.openfeign.EnableFeignClients;

/**
 * 系统管理服务入口。
 * <p>负责用户/角色/菜单/组织/字典等基础数据 CRUD</p>
 */
@EnableDiscoveryClient
@EnableFeignClients(basePackages = "com.agent.platform.system.feign")
@SpringBootApplication(scanBasePackages = {"com.agent.platform.system", "com.agent.platform.common"})
@MapperScan("com.agent.platform.system.mapper")
public class AgentSystemApplication {

    public static void main(String[] args) {
        SpringApplication.run(AgentSystemApplication.class, args);
    }
}
