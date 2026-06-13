# API 速查

> 统一前缀：`/api`
> 统一响应：`R<T>` = `{ code, message, data, traceId }`
> 鉴权头：`Authorization: Bearer <accessToken>`

## 1. 认证 `/api/auth`

| 方法 | 路径 | 说明 |
|------|------|------|
| POST | `/auth/login` | 登录，body `{username,password}` |
| POST | `/auth/register` | 注册 |
| POST | `/auth/refresh` | 刷新 token，body `{refreshToken}` |
| POST | `/auth/logout` | 登出 |

## 2. 系统 `/api/system`

| 方法 | 路径 | 说明 |
|------|------|------|
| GET  | `/system/user/page` | 分页 |
| POST | `/system/user` | 新建 |
| PUT  | `/system/user` | 更新 |
| DELETE | `/system/user/{id}` | 删除 |
| POST | `/system/user/{id}/reset-password` | 重置密码 |
| POST | `/system/user/{id}/roles` | 分配角色 |
| GET  | `/system/role/list` | 全部角色 |
| GET  | `/system/menu/tree` | 菜单树 |

## 3. 智能体 `/api/agent`

| 方法 | 路径 | 说明 |
|------|------|------|
| GET  | `/agent/page` | 分页 |
| POST | `/agent` | 新建 |
| GET  | `/agent/{id}` | 详情 |
| POST | `/agent/{id}/invoke` | 同步调用 |
| POST | `/agent/{id}/invoke/stream` | 流式调用 SSE |
| POST | `/agent/{id}/publish` | 发布版本 |
| GET  | `/agent/{id}/versions` | 版本列表 |

## 4. 对话 `/api/conversation`

| 方法 | 路径 | 说明 |
|------|------|------|
| GET  | `/conversation/list` | 我的会话 |
| POST | `/conversation` | 新建会话 |
| GET  | `/conversation/{id}/messages` | 历史消息 |
| POST | `/conversation/{id}/message` | 发送消息 (SSE) |
| DELETE | `/conversation/{id}` | 删除会话 |

## 5. 工作流 `/api/workflow`

| 方法 | 路径 | 说明 |
|------|------|------|
| GET  | `/workflow/list` | 列表 |
| POST | `/workflow` | 新建 |
| GET  | `/workflow/{id}` | 详情（含 nodes/edges） |
| POST | `/workflow/{id}/execute` | 执行，返回 executionId |
| GET  | `/workflow/execution/{execId}` | 执行详情 |
| POST | `/workflow/execution/{execId}/cancel` | 取消 |

## 6. 知识库 `/api/knowledge`

| 方法 | 路径 | 说明 |
|------|------|------|
| GET  | `/knowledge/doc/list` | 文档列表 |
| POST | `/knowledge/doc/upload` | 上传（multipart） |
| DELETE | `/knowledge/doc/{id}` | 删除 |
| POST | `/knowledge/search` | 检索 |
| GET  | `/knowledge/{docId}/chunks` | 切片预览 |

## 7. 模型 `/api/model`

| 方法 | 路径 | 说明 |
|------|------|------|
| GET  | `/model/providers` | 可用模型 |
| POST | `/model/chat` | 同步聊天 |
| POST | `/model/chat/stream` | 流式聊天 (SSE) |
| GET  | `/model/token-usage` | 用量 |

## 8. 工具 `/api/tool`

| 方法 | 路径 | 说明 |
|------|------|------|
| GET  | `/tool/list` | 工具市场 |
| POST | `/tool/invoke` | 调用工具 |

## 9. 文件 `/api/file`

| 方法 | 路径 | 说明 |
|------|------|------|
| POST | `/file/upload` | 上传 |
| GET  | `/file/{id}/url` | 获取下载链接 |
| DELETE | `/file/{id}` | 删除 |

## 10. 监控 `/api/monitor`

| 方法 | 路径 | 说明 |
|------|------|------|
| GET  | `/monitor/audit-log/page` | 操作日志 |
| GET  | `/monitor/exception-log/page` | 异常日志 |
| GET  | `/monitor/stats` | 实时统计 |
