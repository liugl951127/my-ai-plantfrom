# agent-file

文件 / 对象存储服务 (MinIO)

## 端口
默认 `server.port` 见 `application.yml`

## 构建 & 启动
```bash
mvn -pl agent-file -am clean package -DskipTests
mvn -pl agent-file spring-boot:run
```

## API
- `GET /` —— 健康检查
