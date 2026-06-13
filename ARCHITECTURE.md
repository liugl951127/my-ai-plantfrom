# 大模型智能体平台 (LLM My AI Platform) 架构设计

## 1. 技术栈总览

| 类别 | 选型 | 用途 |
|------|------|------|
| 微服务框架 | Spring Boot 3.2 + Spring Cloud 2023 | 服务基础 |
| 服务注册/配置 | Nacos 2.3 | 注册中心 + 配置中心 |
| 网关 | Spring Cloud Gateway | 统一入口、鉴权、限流 |
| 服务调用 | OpenFeign + LoadBalancer | RPC |
| 熔断 | Sentinel / Resilience4j | 容错 |
| 分布式 ID | Snowflake + Redisson | 全局唯一 ID |
| 分布式锁 | Redisson | 并发控制 |
| ORM | MyBatis-Plus 3.5 | 持久化 |
| 数据库 | MySQL 8.0 | 主存储 |
| 缓存 | Redis 7 (Cluster) | 会话/缓存/限流 |
| 搜索引擎 | Elasticsearch 8 | 知识库 RAG |
| 工作流 | 自研 DAG 引擎 (MyBatis 持久化) | Agent 工作流编排 |
| 大模型 SDK | Spring AI + 自研适配层 | 多模型接入 |
| 消息队列 | RocketMQ / Kafka (可选) | 异步任务、审计 |
| 对象存储 | MinIO | 文件、向量、模型权重 |
| 前端 | Vue 3 + Vite + TypeScript | 管理后台 |
| UI 库 | Element Plus | 后台组件 |
| 工作流编辑器 | AntV X6 / LogicFlow | 可视化编排 |
| 状态管理 | Pinia | 前端状态 |
| HTTP | Axios | 请求 |
| 实时通信 | WebFlux SSE | 流式对话 |
| 容器化 | Docker + Docker Compose | 一键部署 |

## 2. 微服务模块划分

```
my-ai-plantfrom (root)
├── agent-common              # 公共组件：统一响应、异常、工具类
├── agent-gateway             # Spring Cloud Gateway 网关
├── agent-auth               # 认证服务 (OAuth2 + JWT)
├── agent-system             # 用户/角色/权限/组织/菜单
├── agent-file               # 文件/对象存储服务
├── agent-model              # 大模型接入 (多模型路由/适配/计费)
├── agent-agent              # 智能体管理 (Agent CRUD/版本/发布)
├── agent-conversation       # 对话服务 (会话/消息/记忆)
├── agent-workflow           # 工作流引擎 (DAG/节点/执行)
├── agent-knowledge          # 知识库 (文档/切片/ES/Embedding)
├── agent-tool               # 工具插件 (函数调用/工具市场)
├── agent-monitor            # 监控/审计/日志
└── agent-ui                 # Vue3 前端
```

## 3. 数据架构 (核心表)

- `sys_user / sys_role / sys_menu / sys_org` — RBAC
- `agt_agent / agt_agent_version / agt_agent_publish` — 智能体
- `agt_conversation / agt_message / agt_memory` — 对话
- `wkf_workflow / wkf_node / wkf_edge / wkf_execution / wkf_task` — 工作流
- `kn_document / kn_chunk / kn_embedding` — 知识库
- `mdl_model_provider / mdl_model / mdl_token_usage` — 模型
- `tool_plugin / tool_invocation_log` — 工具

## 4. 关键流程

### 4.1 Agent 对话 (流式)
```
用户 → Gateway → auth → conversation
            ↓ SSE
       agent-core (组装 prompt: system + memory + RAG + tools)
            ↓
       model-router (选择模型)
            ↓ stream
       LLM Provider (OpenAI/Claude/Qwen/DeepSeek/...)
            ↓
       工具调用? → tool-executor → 反馈
            ↓
       持久化到 MySQL + Redis 会话缓存
            ↓ SSE 推回前端
```

### 4.2 工作流执行
```
触发 → 解析 DAG → 拓扑排序 → 任务调度器
     → 节点执行 (LLM 节点/工具节点/条件节点/代码节点/HTTP节点)
     → 中间结果入上下文
     → 失败重试 / 人工干预
     → 全量审计入 MySQL
```

### 4.3 RAG 检索
```
文档上传 → 解析(分页/段落) → 切片 → Embedding
       → ES 存储 (dense_vector + ik_max_word)
查询 → Query Rewrite → 向量召回 → BM25 重排 → LLM 改写
```

## 5. 部署形态

- 开发环境：docker-compose 一键起
- 生产：K8s + Helm (留接口，本期不强制)
- Nacos 集群 / MySQL 主从 / Redis 集群 / ES 集群（脚本可切换单节点）

## 6. .sh 脚本约定

每个模块下都生成 `gen-<module>.sh`，作用：
1. 创建模块目录结构
2. 输出 `mvn` 命令骨架
3. 写入 `pom.xml` 模板
4. 提示后续填充业务代码

根目录 `gen-all.sh` 调用所有模块脚本，`init-db.sh` 初始化数据库，`start-all.sh` 一键启动。
