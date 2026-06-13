# agent-model

大模型接入：多模型路由 / 适配 / 计费

## 端口
默认 `server.port` 见 `application.yml`

## 构建 & 启动
```bash
mvn -pl agent-model -am clean package -DskipTests
mvn -pl agent-model spring-boot:run
```

## API
- `GET /` —— 健康检查
