# agent-gateway

Spring Cloud Gateway 网关服务

## 端口
默认 `server.port` 见 `application.yml`

## 构建 & 启动
```bash
mvn -pl agent-gateway -am clean package -DskipTests
mvn -pl agent-gateway spring-boot:run
```

## API
- `GET /` —— 健康检查
