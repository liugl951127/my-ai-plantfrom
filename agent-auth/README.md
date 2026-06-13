# agent-auth

认证服务：OAuth2 / JWT 签发与校验

## 端口
默认 `server.port` 见 `application.yml`

## 构建 & 启动
```bash
mvn -pl agent-auth -am clean package -DskipTests
mvn -pl agent-auth spring-boot:run
```

## API
- `GET /` —— 健康检查
