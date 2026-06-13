# agent-knowledge

知识库 RAG：文档 / 切片 / Embedding / 检索

## 端口
默认 `server.port` 见 `application.yml`

## 构建 & 启动
```bash
mvn -pl agent-knowledge -am clean package -DskipTests
mvn -pl agent-knowledge spring-boot:run
```

## API
- `GET /` —— 健康检查
