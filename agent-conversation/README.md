# agent-conversation

对话服务：会话 / 消息 / 记忆 / SSE 流式

## 端口
默认 `server.port` 见 `application.yml`

## 构建 & 启动
```bash
mvn -pl agent-conversation -am clean package -DskipTests
mvn -pl agent-conversation spring-boot:run
```

## API
- `GET /` —— 健康检查
