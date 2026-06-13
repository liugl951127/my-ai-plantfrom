# agent-tool

工具插件：函数调用 / 工具市场

## 端口
默认 `server.port` 见 `application.yml`

## 构建 & 启动
```bash
mvn -pl agent-tool -am clean package -DskipTests
mvn -pl agent-tool spring-boot:run
```

## API
- `GET /` —— 健康检查
