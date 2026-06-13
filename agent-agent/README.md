# agent-agent

智能体管理：Agent CRUD / 版本 / 发布

## 端口
默认 `server.port` 见 `application.yml`

## 构建 & 启动
```bash
mvn -pl agent-agent -am clean package -DskipTests
mvn -pl agent-agent spring-boot:run
```

## API
- `GET /` —— 健康检查
