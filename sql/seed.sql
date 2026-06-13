-- =====================================================================
-- 种子数据
-- 默认管理员 admin / admin123
-- 默认角色、菜单、模型 Provider、工具插件
-- =====================================================================

USE `agent_platform`;

-- 默认用户 (密码 admin123, BCrypt cost=10)
-- 注：真实生产请用 BCrypt 工具重新生成
INSERT INTO `sys_user` (`id`, `username`, `password`, `nickname`, `email`, `status`, `deleted`, `create_time`, `update_time`)
VALUES
(1, 'admin', '$2a$10$N4iVx0DpqA8s1OZhY1ZlxO4qA0ZJ7Xkq1qJQYQZQGfH0TkqkYqXqK', '超级管理员', 'admin@agent.local', 1, 0, NOW(), NOW()),
(2, 'demo',  '$2a$10$N4iVx0DpqA8s1OZhY1ZlxO4qA0ZJ7Xkq1qJQYQZQGfH0TkqkYqXqK', '演示用户',   'demo@agent.local',  1, 0, NOW(), NOW());

-- 默认角色
INSERT INTO `sys_role` (`id`, `code`, `name`, `description`, `status`, `deleted`, `create_time`, `update_time`)
VALUES
(1, 'admin',  '超级管理员', '拥有所有权限', 1, 0, NOW(), NOW()),
(2, 'editor', '编辑者',     '可创建/编辑智能体与工作流', 1, 0, NOW(), NOW()),
(3, 'viewer', '访客',       '只读权限', 1, 0, NOW(), NOW());

-- 用户角色关联
INSERT INTO `sys_user_role` (`user_id`, `role_id`) VALUES (1, 1), (2, 2);

-- 顶层菜单
INSERT INTO `sys_menu` (`id`, `parent_id`, `name`, `path`, `component`, `icon`, `perm`, `type`, `sort`, `visible`) VALUES
(1,   0, '工作台',  '/dashboard', 'Dashboard',         'odometer',   '',           1, 1, 1),
(10,  0, '智能体',  '/agent',    'agent/AgentList',   'MagicStick', 'agent:*',   1, 10, 1),
(20,  0, '工作流',  '/workflow', 'workflow/WorkflowList', 'Share',  'workflow:*',1, 20, 1),
(30,  0, '知识库',  '/knowledge','knowledge/KnowledgeList','Reading', 'knowledge:*',1, 30, 1),
(40,  0, '对话',    '/chat',     'conversation/ChatWindow','ChatDotRound','chat:*',1, 40, 1),
(50,  0, '模型管理','/model',    'model/ModelConfig', 'Cpu',        'model:*',   1, 50, 1),
(60,  0, '工具市场','/tool',     'tool/ToolMarket',   'Tools',      'tool:*',    1, 60, 1),
(100, 0, '系统管理','/system',   'Layout',            'Setting',    '',          0, 100,1),
(101,100,'用户管理','/system/user',  'system/User',  'User',        'system:user:*', 1, 1, 1),
(102,100,'角色管理','/system/role',  'system/Role',  'UserFilled',  'system:role:*', 1, 2, 1),
(103,100,'菜单管理','/system/menu',  'system/Menu',  'Menu',        'system:menu:*', 1, 3, 1);

-- 模型 Provider 示例
INSERT INTO `mdl_model_provider` (`id`, `code`, `name`, `base_url`, `api_key`, `enabled`, `config_json`) VALUES
(1, 'openai',   'OpenAI',     'https://api.openai.com/v1',         '${OPENAI_API_KEY}',  1, '{"defaultModel":"gpt-4o-mini"}'),
(2, 'deepseek', 'DeepSeek',   'https://api.deepseek.com/v1',       '${DEEPSEEK_API_KEY}',1, '{"defaultModel":"deepseek-chat"}'),
(3, 'qwen',     '通义千问',    'https://dashscope.aliyuncs.com/compatible-mode/v1', '${QWEN_API_KEY}', 1, '{"defaultModel":"qwen-plus"}'),
(4, 'zhipu',    '智谱',       'https://open.bigmodel.cn/api/paas/v4', '${ZHIPU_API_KEY}', 1, '{"defaultModel":"glm-4-flash"}'),
(5, 'ollama',   'Ollama 本地', 'http://localhost:11434/v1',        '',                  1, '{"defaultModel":"llama3.1"}');

-- 工具插件示例
INSERT INTO `tool_plugin` (`id`, `code`, `name`, `description`, `schema`, `enabled`, `builtin`) VALUES
(1, 'http',       'HTTP 请求',     '发送 HTTP 请求到任意 URL', '{"type":"object","properties":{"method":{"type":"string","enum":["GET","POST","PUT","DELETE"]},"url":{"type":"string"},"headers":{"type":"object"},"body":{"type":"object"}},"required":["method","url"]}', 1, 1),
(2, 'calculator', '计算器',         '执行算术表达式',         '{"type":"object","properties":{"expression":{"type":"string"}},"required":["expression"]}', 1, 1),
(3, 'search',     '联网搜索',       '调用搜索引擎（需配置 API Key）', '{"type":"object","properties":{"query":{"type":"string"},"topK":{"type":"integer","default":5}},"required":["query"]}', 1, 1),
(4, 'datetime',   '日期时间',       '获取当前时间或格式化',   '{"type":"object","properties":{"format":{"type":"string"}},"required":[]}', 1, 1);

-- 示例 Agent：通用助手
INSERT INTO `agt_agent` (`id`, `name`, `code`, `description`, `system_prompt`, `model_code`, `model_params`, `tools`, `status`, `owner_id`, `create_time`, `update_time`) VALUES
(1, '通用助手', 'general-assistant', '能回答一般性问题，可调用工具与检索知识库',
 '你是一名专业、友善、严谨的 AI 助手。请用简洁清晰的中文回答用户问题。',
 'openai', '{"temperature":0.7,"max_tokens":2048}', '["http","calculator","datetime"]', 1, 1, NOW(), NOW()),
(2, '研发工程师', 'dev-engineer', '专注代码生成、审查、调试',
 '你是一名资深软件工程师，擅长 Java/Spring/分布式系统。请给出可运行、可生产化的代码示例。',
 'deepseek', '{"temperature":0.3,"max_tokens":4096}', '["http","search"]', 1, 1, NOW(), NOW());

-- 示例工作流
INSERT INTO `wkf_workflow` (`id`, `name`, `code`, `description`, `graph`, `status`, `owner_id`, `create_time`, `update_time`) VALUES
(1, '联网搜索问答', 'web-qa', '用户提问 → 搜索 → 总结',
 '{"nodes":[{"id":"start","type":"start"},{"id":"search","type":"tool","toolCode":"search"},{"id":"summarize","type":"llm"},{"id":"end","type":"end"}],"edges":[{"from":"start","to":"search"},{"from":"search","to":"summarize"},{"from":"summarize","to":"end"}]}',
 1, 1, NOW(), NOW());
