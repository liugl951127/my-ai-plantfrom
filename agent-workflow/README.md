# agent-workflow

工作流引擎：DAG / 节点 / 调度 / 执行

## 端口
默认 `server.port` 见 `application.yml`

## 构建 & 启动
```bash
mvn -pl agent-workflow -am clean package -DskipTests
mvn -pl agent-workflow spring-boot:run
```

## API
- `GET /` —— 健康检查
