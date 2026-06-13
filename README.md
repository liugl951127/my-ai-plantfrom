# 大模型智能体平台 (My AI Platform)

> 基于 **Spring Cloud + Vue3 + Nacos + 工作流 (MyBatis 持久化) + MySQL + Elasticsearch + Redis** 打造的自研大模型 Agent 平台。
> 一站式智能体编排 / RAG 知识库 / 流式对话 / 工具调用 / 流程引擎。

## 特性

- **微服务架构**：12 个 Spring Cloud 模块，使用 Nacos 做注册中心 + 配置中心
- **多模型路由**：内置 OpenAI / DeepSeek / Qwen / 智谱 / Ollama 适配层
- **RAG 知识库**：文档上传 → 切片 → Embedding → Elasticsearch 向量检索 → 重排 → 改写
- **可视化工作流**：自研 DAG 引擎，节点类型 start/llm/tool/condition/code/http/end，前端用 AntV X6 可视化
- **流式对话**：WebFlux SSE 输出，对话短期记忆入 Redis、长期持久化 MySQL
- **工具市场**：SPI 插件机制，Http / 计算 / 搜索等开箱即用
- **统一鉴权**：JWT + 网关 GlobalFilter，下游服务无侵入
- **容器化**：docker-compose 一键拉起 MySQL/Redis/ES/Nacos/MinIO

## 架构图

```mermaid
flowchart LR
    U[用户] --> GW[agent-gateway]
    GW --> A[agent-auth]
    GW --> S[agent-system]
    GW --> C[agent-conversation]
    GW --> AG[agent-agent]
    GW --> W[agent-workflow]
    GW --> K[agent-knowledge]
    GW --> M[agent-model]
    GW --> T[agent-tool]
    GW --> F[agent-file]
    GW --> MO[agent-monitor]
    M --> LLM[(大模型 API)]
    K --> ES[(Elasticsearch)]
    A --> R[(Redis)]
    S --> DB[(MySQL)]
    C --> DB
    W --> DB
    F --> MinIO[(MinIO)]
    M --> DB
```

## 目录结构

```
my-ai-plantfrom/
├── pom.xml                          # 父 POM (Spring Boot 3.2.5 / Cloud 2023.0.1)
├── docker-compose.yml               # 中间件编排
├── sql/
│   ├── init.sql                     # 所有核心表 DDL
│   └── seed.sql                     # 种子数据
├── agent-common/                    # 公共组件
├── agent-gateway/                   # Spring Cloud Gateway
├── agent-auth/                      # 认证 (JWT)
├── agent-system/                    # 用户/角色/菜单
├── agent-model/                     # 大模型接入 + 路由
├── agent-agent/                     # 智能体管理
├── agent-conversation/              # 对话 + 记忆 + SSE
├── agent-workflow/                  # 工作流 DAG 引擎
├── agent-knowledge/                 # 知识库 (ES 向量)
├── agent-tool/                      # 工具插件 (SPI)
├── agent-file/                      # 文件 (MinIO)
├── agent-monitor/                   # 监控审计
├── agent-ui/                        # Vue3 前端
└── scripts/                         # 生成与运维脚本
    ├── gen-common.sh ... gen-ui.sh  # 每个模块的生成脚本
    ├── gen-all.sh                   # 一键全量生成
    ├── init-db.sh                   # 初始化数据库
    ├── start-all.sh                 # 启动所有服务
    ├── build-all.sh                 # 编译打包
    ├── dev.sh                       # 开发模式
    └── install-all.sh               # 依赖检查
```

## 快速开始（10 分钟跑起来）

### 1. 准备环境
- JDK 17+
- Maven 3.9+
- Node.js 20+
- Docker & Docker Compose

执行 `./scripts/install-all.sh` 检查依赖。

### 2. 拉起中间件
```bash
cd scripts
./start-all.sh middleware
# 等 1-2 分钟，访问 http://localhost:8848/nacos 查看 Nacos 控制台
```

### 3. 初始化数据库
```bash
./scripts/init-db.sh
# 默认连 127.0.0.1:3306 root/root，可通过环境变量覆盖
```

### 4. 启动后端（开发模式）
```bash
./scripts/dev.sh backend
# 或单独启动：mvn -pl agent-auth spring-boot:run
```

### 5. 启动前端
```bash
cd agent-ui
npm install
npm run dev
# 访问 http://localhost:5173
```

### 6. 体验默认账号
- 用户名：`admin`
- 密码：`admin123`

## 模块说明

| 模块 | 端口 | 职责 |
|------|------|------|
| agent-gateway | 9000 | 统一入口、路由、鉴权、限流 |
| agent-auth | 9001 | JWT 颁发/校验、登录、注册、OAuth |
| agent-system | 9002 | 用户/角色/菜单/组织/字典 |
| agent-model | 9003 | 多模型适配、Token 计量、限流 |
| agent-agent | 9004 | 智能体 CRUD、版本、发布、调用 |
| agent-conversation | 9005 | 会话、消息、记忆、SSE 流式 |
| agent-workflow | 9006 | DAG 引擎、节点执行、审计 |
| agent-knowledge | 9007 | 文档/切片/ES 向量检索 |
| agent-tool | 9008 | 工具 SPI、工具市场、调用日志 |
| agent-file | 9009 | MinIO 集成、文件元数据 |
| agent-monitor | 9010 | 审计/日志/Actuator |

## .sh 脚本约定

每个 `gen-<module>.sh` 脚本都：
1. 自包含、可重复执行（idempotent）
2. 创建模块目录结构
3. 写入 pom.xml / Application.java / application.yml / Controller 骨架
4. 写入 README 说明模块职责
5. 输出彩色日志提示下一步

`gen-all.sh` 串行调用所有 13 个模块脚本，失败立即退出。

## 路线图

- [x] 12 个微服务骨架
- [x] 多模型路由
- [x] 工作流 DAG
- [x] RAG 知识库
- [x] 工具 SPI
- [ ] 多租户
- [ ] K8s Helm 编排
- [ ] 模型微调集成
- [ ] Agent 评测集

## 许可

MIT
