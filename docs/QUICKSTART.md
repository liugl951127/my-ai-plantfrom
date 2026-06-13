# QUICKSTART — 10 分钟跑起来

## 0. 系统要求

| 依赖 | 版本 | 检查命令 |
|------|------|---------|
| JDK | 17+ | `java -version` |
| Maven | 3.9+ | `mvn -version` |
| Node.js | 20+ | `node -v` |
| Docker | 24+ | `docker -v` |
| Docker Compose | v2 | `docker compose version` |

快速检查：
```bash
./scripts/install-all.sh
```

## 1. 启动中间件

```bash
cd scripts
./start-all.sh middleware
```

会启动：
- MySQL 8.0 (3306)
- Redis 7 (6379)
- Elasticsearch 8.11 (9200)
- Kibana (5601)
- Nacos 2.3 (8848/9848)
- MinIO (9000/9001)

查看日志：
```bash
docker compose -f ../docker-compose.yml logs -f
```

等待健康（~1 分钟）：
```bash
curl http://localhost:8848/nacos/
curl http://localhost:9200/_cluster/health
```

## 2. 初始化数据库

```bash
./scripts/init-db.sh
# 默认连 root/root@127.0.0.1:3306
# 覆盖：MYSQL_USER=app MYSQL_PWD=xxx ./scripts/init-db.sh
```

## 3. 启动后端

**方式 A：开发模式（推荐）**
```bash
./scripts/dev.sh backend
# 会并行启动 gateway/auth/system/model/agent/conversation/workflow/knowledge/tool/file/monitor
```

**方式 B：单独启动**
```bash
mvn -pl agent-auth spring-boot:run
mvn -pl agent-conversation spring-boot:run
# ...
```

**方式 C：生产模式**
```bash
./scripts/build-all.sh
java -jar agent-auth/target/agent-auth-1.0.0.jar
```

## 4. 启动前端

```bash
cd ../agent-ui
npm install
npm run dev
# http://localhost:5173
```

## 5. 体验

- 浏览器访问 `http://localhost:5173`
- 登录：`admin / admin123`
- 进入「智能体」→「创建 Agent」→ 配置 system prompt → 选择模型 → 调试运行
- 进入「工作流」→ 拖拽节点 → 设计 DAG → 执行
- 进入「知识库」→ 上传 PDF/Word → 自动切片入库 → 在 Agent 调试时引用

## 6. 常见问题

### Q: 端口冲突
修改 `docker-compose.yml` 端口映射或服务 `application.yml` 中的 `server.port`。

### Q: Nacos 拉不到配置
1. 确认 Nacos 已健康：`curl http://localhost:8848/nacos/`
2. 在 Nacos 控制台新建命名空间 `my-ai-plantfrom`，把配置 `my-ai-plantfrom.yaml` 放进去
3. 或先在 `application.yml` 去掉 `config.import`，全部走本地配置

### Q: ES 启动失败
ES 8 默认要求 `vm.max_map_count >= 262144`：
```bash
sudo sysctl -w vm.max_map_count=262144
```

### Q: 前端 npm install 卡住
换镜像：
```bash
npm config set registry https://registry.npmmirror.com
```

## 7. 关停

```bash
cd scripts
./start-all.sh stop
# 或：
docker compose -f ../docker-compose.yml down
```
