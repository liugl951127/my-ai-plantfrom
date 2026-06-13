# agent-monitor

监控 / 审计 / 日志 (Actuator + Prometheus)

## 端口
默认 `server.port` 见 `application.yml`

## 构建 & 启动
```bash
mvn -pl agent-monitor -am clean package -DskipTests
mvn -pl agent-monitor spring-boot:run
```

## API
- `GET /` —— 健康检查
