# 模块详解

## 1. agent-common
**职责**：跨服务通用工具与基础类。
**关键类**：
- `com.agent.platform.common.result.R` — 统一响应封装
- `com.agent.platform.common.exception.BusinessException` + `GlobalExceptionHandler` — 业务异常与统一处理
- `com.agent.platform.common.util.JsonUtils` — Jackson 封装
- `com.agent.platform.common.util.JwtUtils` — JWT 签发/解析（jjwt 0.12.5）
- `com.agent.platform.common.base.BaseController` — Controller 基类
- `com.agent.platform.common.base.PageRequest/PageResult` — 分页对象
- `com.agent.platform.common.constant.CommonConstants` — 通用常量

**依赖**：无业务依赖
**打包方式**：jar
**注册到 Nacos**：否

## 2. agent-gateway
**职责**：统一入口，路由分发，网关层鉴权。
**端口**：9000
**关键类**：
- `AgentGatewayApplication`
- `AuthGlobalFilter` — 从请求头解析 JWT 写入请求属性
- `CorsConfig` — 跨域
- `GatewayFallbackHandler` — 降级

**路由**：
```
/api/auth/**       -> agent-auth
/api/system/**     -> agent-system
/api/conversation/**-> agent-conversation
/api/agent/**      -> agent-agent
/api/workflow/**   -> agent-workflow
/api/knowledge/**  -> agent-knowledge
/api/model/**      -> agent-model
/api/tool/**       -> agent-tool
/api/file/**       -> agent-file
/api/monitor/**    -> agent-monitor
```

## 3. agent-auth
**职责**：账号体系，JWT 颁发。
**端口**：9001
**关键类**：
- `AuthController` — 登录/注册/刷新
- `AuthServiceImpl` — 业务逻辑，refresh token 落 Redis
- `JwtUtils` 调用

**默认账号**：`admin / admin123`（演示用，生产请改 SQL seed）

## 4. agent-system
**职责**：用户/角色/菜单/组织/字典。
**端口**：9002
**关键表**：sys_user / sys_role / sys_menu / sys_org / sys_dict / sys_user_role / sys_role_menu
**关键 Controller**：UserController / RoleController / MenuController

## 5. agent-model
**职责**：大模型统一接入。
**端口**：9003
**关键接口**：
- `ChatModelRouter` — 根据 agent 配置路由到具体 provider
- `ModelProvider` SPI — OpenAI / DeepSeek / Qwen / 智谱 / Ollama
- `OpenAiCompatibleProvider` — 通用 OpenAI 协议适配（覆盖多数国产模型）
- `OllamaProvider` — 本地模型

**关键 API**：
- `POST /model/chat` 同步
- `POST /model/chat/stream` SSE 流式
- `GET  /model/token-usage` token 计量

## 6. agent-agent
**职责**：智能体管理。
**端口**：9004
**关键表**：agt_agent / agt_agent_version / agt_agent_publish
**关键功能**：
- 智能体 CRUD
- 多版本管理
- 灰度发布
- 调试运行

## 7. agent-conversation
**职责**：会话与对话。
**端口**：9005
**关键表**：agt_conversation / agt_message
**关键功能**：
- 短期记忆：Redis（最近 N 轮）
- 长期记忆：MySQL（压缩摘要）
- SSE 流式输出
- 多智能体切换

## 8. agent-workflow
**职责**：DAG 工作流引擎。
**端口**：9006
**关键表**：wkf_workflow / wkf_node / wkf_edge / wkf_execution / wkf_task
**节点类型**：
- start / end
- llm：调用模型
- tool：调用工具插件
- condition：条件分支
- code：执行 Java/Groovy
- http：HTTP 请求

**执行**：拓扑排序 → 异步调度 → 失败重试 → 审计

## 9. agent-knowledge
**职责**：RAG 知识库。
**端口**：9007
**关键表**：kn_document / kn_chunk
**关键索引**（ES）：`dense_vector(1024)` + `text` (BM25)
**关键流程**：
- 上传 → 解析 (Tika) → 切片 (RecursiveCharacterTextSplitter) → Embedding → ES
- 检索 → 向量召回 + BM25 → RRF 重排 → LLM 改写

## 10. agent-tool
**职责**：工具插件。
**端口**：9008
**关键类**：`ToolPlugin` SPI 接口
**内置工具**：
- `HttpTool` — 通用 HTTP
- `CalculatorTool` — 表达式计算
- `SearchTool` — 联网搜索（可对接 Bing/Serper）

**关键表**：tool_plugin / tool_invocation_log

## 11. agent-file
**职责**：文件存储。
**端口**：9009
**存储**：MinIO
**关键表**：file_object

## 12. agent-monitor
**职责**：监控与审计。
**端口**：9010
**关键功能**：
- Actuator + Prometheus 端点
- 操作日志（@OperationLog 注解 + AOP）
- 接口调用统计
- 异常告警
