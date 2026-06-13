-- =====================================================================
-- 大模型智能体平台 — 数据库初始化脚本
-- MySQL 8.0+ / utf8mb4
-- =====================================================================

CREATE DATABASE IF NOT EXISTS `agent_platform`
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;

USE `agent_platform`;

-- ----------------------- 系统管理 -----------------------

DROP TABLE IF EXISTS `sys_user`;
CREATE TABLE `sys_user` (
    `id`          BIGINT       NOT NULL COMMENT '雪花 id',
    `username`    VARCHAR(64)  NOT NULL COMMENT '登录名',
    `password`    VARCHAR(255) NOT NULL COMMENT 'BCrypt 哈希',
    `nickname`    VARCHAR(64)           DEFAULT NULL,
    `email`       VARCHAR(128)          DEFAULT NULL,
    `phone`       VARCHAR(32)           DEFAULT NULL,
    `avatar`      VARCHAR(255)          DEFAULT NULL,
    `status`      TINYINT      NOT NULL DEFAULT 1 COMMENT '0=禁用 1=启用',
    `org_id`      BIGINT                DEFAULT NULL,
    `deleted`     TINYINT      NOT NULL DEFAULT 0,
    `create_by`   BIGINT                DEFAULT NULL,
    `update_by`   BIGINT                DEFAULT NULL,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_username` (`username`),
    KEY `idx_email` (`email`),
    KEY `idx_org` (`org_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

DROP TABLE IF EXISTS `sys_role`;
CREATE TABLE `sys_role` (
    `id`          BIGINT       NOT NULL,
    `code`        VARCHAR(64)  NOT NULL,
    `name`        VARCHAR(64)  NOT NULL,
    `description` VARCHAR(255)          DEFAULT NULL,
    `status`      TINYINT      NOT NULL DEFAULT 1,
    `deleted`     TINYINT      NOT NULL DEFAULT 0,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色表';

DROP TABLE IF EXISTS `sys_menu`;
CREATE TABLE `sys_menu` (
    `id`          BIGINT       NOT NULL,
    `parent_id`   BIGINT       NOT NULL DEFAULT 0,
    `name`        VARCHAR(64)  NOT NULL,
    `path`        VARCHAR(255)          DEFAULT NULL,
    `component`   VARCHAR(255)          DEFAULT NULL,
    `icon`        VARCHAR(64)           DEFAULT NULL,
    `perm`        VARCHAR(128)          DEFAULT NULL,
    `type`        TINYINT      NOT NULL DEFAULT 1 COMMENT '0=目录 1=菜单 2=按钮',
    `sort`        INT          NOT NULL DEFAULT 0,
    `visible`     TINYINT      NOT NULL DEFAULT 1,
    `deleted`     TINYINT      NOT NULL DEFAULT 0,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_parent` (`parent_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='菜单表';

DROP TABLE IF EXISTS `sys_user_role`;
CREATE TABLE `sys_user_role` (
    `user_id` BIGINT NOT NULL,
    `role_id` BIGINT NOT NULL,
    PRIMARY KEY (`user_id`, `role_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS `sys_role_menu`;
CREATE TABLE `sys_role_menu` (
    `role_id` BIGINT NOT NULL,
    `menu_id` BIGINT NOT NULL,
    PRIMARY KEY (`role_id`, `menu_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS `sys_org`;
CREATE TABLE `sys_org` (
    `id`          BIGINT       NOT NULL,
    `parent_id`   BIGINT       NOT NULL DEFAULT 0,
    `name`        VARCHAR(128) NOT NULL,
    `code`        VARCHAR(64)           DEFAULT NULL,
    `sort`        INT          NOT NULL DEFAULT 0,
    `deleted`     TINYINT      NOT NULL DEFAULT 0,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS `sys_dict`;
CREATE TABLE `sys_dict` (
    `id`          BIGINT       NOT NULL,
    `type_code`   VARCHAR(64)  NOT NULL,
    `item_key`    VARCHAR(64)  NOT NULL,
    `item_value`  VARCHAR(255) NOT NULL,
    `sort`        INT          NOT NULL DEFAULT 0,
    `deleted`     TINYINT      NOT NULL DEFAULT 0,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_type_key` (`type_code`, `item_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------- 大模型 -----------------------

DROP TABLE IF EXISTS `mdl_model_provider`;
CREATE TABLE `mdl_model_provider` (
    `id`          BIGINT       NOT NULL,
    `code`        VARCHAR(64)  NOT NULL COMMENT 'openai / deepseek / qwen / zhipu / ollama',
    `name`        VARCHAR(64)  NOT NULL,
    `base_url`    VARCHAR(255)          DEFAULT NULL,
    `api_key`     VARCHAR(255)          DEFAULT NULL,
    `enabled`     TINYINT      NOT NULL DEFAULT 1,
    `config_json` TEXT                  DEFAULT NULL,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS `mdl_token_usage`;
CREATE TABLE `mdl_token_usage` (
    `id`           BIGINT       NOT NULL,
    `user_id`      BIGINT       NOT NULL,
    `agent_id`     BIGINT                DEFAULT NULL,
    `provider`     VARCHAR(64)  NOT NULL,
    `model`        VARCHAR(128) NOT NULL,
    `prompt_tokens`  INT        NOT NULL DEFAULT 0,
    `completion_tokens` INT     NOT NULL DEFAULT 0,
    `total_tokens` INT          NOT NULL DEFAULT 0,
    `cost`         DECIMAL(18,6)         DEFAULT NULL,
    `create_time`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user` (`user_id`),
    KEY `idx_agent` (`agent_id`),
    KEY `idx_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------- 智能体 -----------------------

DROP TABLE IF EXISTS `agt_agent`;
CREATE TABLE `agt_agent` (
    `id`            BIGINT       NOT NULL,
    `name`          VARCHAR(128) NOT NULL,
    `code`          VARCHAR(64)           DEFAULT NULL,
    `description`   VARCHAR(500)          DEFAULT NULL,
    `avatar`        VARCHAR(255)          DEFAULT NULL,
    `category`      VARCHAR(64)           DEFAULT NULL,
    `tags`          VARCHAR(255)          DEFAULT NULL,
    `system_prompt` TEXT,
    `model_code`    VARCHAR(64)           DEFAULT NULL,
    `model_params`  TEXT                  DEFAULT NULL COMMENT 'JSON: temperature, top_p, max_tokens',
    `tools`         TEXT                  DEFAULT NULL COMMENT 'JSON: [tool_code, ...]',
    `knowledge_ids` VARCHAR(500)          DEFAULT NULL,
    `workflow_id`   BIGINT                DEFAULT NULL,
    `status`        TINYINT      NOT NULL DEFAULT 0 COMMENT '0=草稿 1=已发布 2=已下线',
    `owner_id`      BIGINT                DEFAULT NULL,
    `deleted`       TINYINT      NOT NULL DEFAULT 0,
    `create_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_code` (`code`),
    KEY `idx_owner` (`owner_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS `agt_agent_version`;
CREATE TABLE `agt_agent_version` (
    `id`          BIGINT       NOT NULL,
    `agent_id`    BIGINT       NOT NULL,
    `version`     VARCHAR(32)  NOT NULL,
    `snapshot`    LONGTEXT COMMENT 'JSON 快照',
    `note`        VARCHAR(500)          DEFAULT NULL,
    `create_by`   BIGINT                DEFAULT NULL,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_agent_version` (`agent_id`, `version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS `agt_agent_publish`;
CREATE TABLE `agt_agent_publish` (
    `id`          BIGINT       NOT NULL,
    `agent_id`    BIGINT       NOT NULL,
    `version_id`  BIGINT       NOT NULL,
    `channel`     VARCHAR(32)  NOT NULL DEFAULT 'default',
    `ratio`       INT          NOT NULL DEFAULT 100,
    `start_time`  DATETIME              DEFAULT NULL,
    `end_time`    DATETIME              DEFAULT NULL,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_agent` (`agent_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------- 对话 -----------------------

DROP TABLE IF EXISTS `agt_conversation`;
CREATE TABLE `agt_conversation` (
    `id`          BIGINT       NOT NULL,
    `user_id`     BIGINT       NOT NULL,
    `agent_id`    BIGINT                DEFAULT NULL,
    `title`       VARCHAR(255)          DEFAULT NULL,
    `summary`     TEXT                  DEFAULT NULL,
    `deleted`     TINYINT      NOT NULL DEFAULT 0,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user` (`user_id`),
    KEY `idx_agent` (`agent_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS `agt_message`;
CREATE TABLE `agt_message` (
    `id`             BIGINT       NOT NULL,
    `conversation_id` BIGINT      NOT NULL,
    `role`           VARCHAR(16)  NOT NULL COMMENT 'user / assistant / system / tool',
    `content`        LONGTEXT,
    `tool_calls`     TEXT                  DEFAULT NULL COMMENT 'JSON',
    `tool_call_id`   VARCHAR(64)           DEFAULT NULL,
    `tokens`         INT          NOT NULL DEFAULT 0,
    `latency_ms`     INT          NOT NULL DEFAULT 0,
    `create_time`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_conv` (`conversation_id`),
    KEY `idx_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS `agt_memory`;
CREATE TABLE `agt_memory` (
    `id`          BIGINT       NOT NULL,
    `user_id`     BIGINT       NOT NULL,
    `agent_id`    BIGINT                DEFAULT NULL,
    `type`        VARCHAR(16)  NOT NULL COMMENT 'short / long / fact',
    `content`     TEXT         NOT NULL,
    `embedding_id` VARCHAR(64)          DEFAULT NULL,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user_agent` (`user_id`, `agent_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------- 工作流 -----------------------

DROP TABLE IF EXISTS `wkf_workflow`;
CREATE TABLE `wkf_workflow` (
    `id`          BIGINT       NOT NULL,
    `name`        VARCHAR(128) NOT NULL,
    `code`        VARCHAR(64)           DEFAULT NULL,
    `description` VARCHAR(500)          DEFAULT NULL,
    `graph`       LONGTEXT COMMENT 'JSON: nodes/edges',
    `status`      TINYINT      NOT NULL DEFAULT 0 COMMENT '0=草稿 1=已发布',
    `owner_id`    BIGINT                DEFAULT NULL,
    `deleted`     TINYINT      NOT NULL DEFAULT 0,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS `wkf_execution`;
CREATE TABLE `wkf_execution` (
    `id`          BIGINT       NOT NULL,
    `workflow_id` BIGINT       NOT NULL,
    `user_id`     BIGINT                DEFAULT NULL,
    `input`       LONGTEXT,
    `output`      LONGTEXT,
    `status`      VARCHAR(16)  NOT NULL DEFAULT 'RUNNING' COMMENT 'RUNNING/SUCCESS/FAILED/CANCELED',
    `error`       TEXT                  DEFAULT NULL,
    `start_time`  DATETIME              DEFAULT NULL,
    `end_time`    DATETIME              DEFAULT NULL,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_wf` (`workflow_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS `wkf_task`;
CREATE TABLE `wkf_task` (
    `id`           BIGINT       NOT NULL,
    `execution_id` BIGINT       NOT NULL,
    `node_id`      VARCHAR(64)  NOT NULL,
    `node_type`    VARCHAR(32)  NOT NULL,
    `status`       VARCHAR(16)  NOT NULL DEFAULT 'PENDING',
    `input`        LONGTEXT,
    `output`       LONGTEXT,
    `retry_count`  INT          NOT NULL DEFAULT 0,
    `cost_ms`      INT          NOT NULL DEFAULT 0,
    `start_time`   DATETIME              DEFAULT NULL,
    `end_time`     DATETIME              DEFAULT NULL,
    `create_time`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_exec` (`execution_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------- 知识库 -----------------------

DROP TABLE IF EXISTS `kn_document`;
CREATE TABLE `kn_document` (
    `id`          BIGINT       NOT NULL,
    `kb_id`       BIGINT       NOT NULL COMMENT '知识库 id',
    `name`        VARCHAR(255) NOT NULL,
    `type`        VARCHAR(32)           DEFAULT NULL COMMENT 'pdf/word/markdown/...',
    `size`        BIGINT       NOT NULL DEFAULT 0,
    `url`         VARCHAR(500)          DEFAULT NULL,
    `status`      VARCHAR(16)  NOT NULL DEFAULT 'PARSING' COMMENT 'PARSING/READY/FAILED',
    `chunk_count` INT          NOT NULL DEFAULT 0,
    `owner_id`    BIGINT                DEFAULT NULL,
    `deleted`     TINYINT      NOT NULL DEFAULT 0,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `update_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_kb` (`kb_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS `kn_chunk`;
CREATE TABLE `kn_chunk` (
    `id`          BIGINT       NOT NULL,
    `doc_id`      BIGINT       NOT NULL,
    `kb_id`       BIGINT       NOT NULL,
    `seq`         INT          NOT NULL,
    `content`     MEDIUMTEXT   NOT NULL,
    `token_count` INT          NOT NULL DEFAULT 0,
    `es_id`       VARCHAR(64)           DEFAULT NULL COMMENT 'ES 文档 id',
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_doc` (`doc_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------- 工具 -----------------------

DROP TABLE IF EXISTS `tool_plugin`;
CREATE TABLE `tool_plugin` (
    `id`          BIGINT       NOT NULL,
    `code`        VARCHAR(64)  NOT NULL,
    `name`        VARCHAR(128) NOT NULL,
    `description` VARCHAR(500)          DEFAULT NULL,
    `schema`      TEXT         NOT NULL COMMENT 'JSON Schema 入参',
    `endpoint`    VARCHAR(255)          DEFAULT NULL,
    `enabled`     TINYINT      NOT NULL DEFAULT 1,
    `builtin`     TINYINT      NOT NULL DEFAULT 0,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_code` (`code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS `tool_invocation_log`;
CREATE TABLE `tool_invocation_log` (
    `id`          BIGINT       NOT NULL,
    `tool_code`   VARCHAR(64)  NOT NULL,
    `user_id`     BIGINT                DEFAULT NULL,
    `agent_id`    BIGINT                DEFAULT NULL,
    `input`       TEXT,
    `output`      TEXT,
    `success`     TINYINT      NOT NULL DEFAULT 1,
    `cost_ms`     INT          NOT NULL DEFAULT 0,
    `error`       TEXT                  DEFAULT NULL,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_tool` (`tool_code`),
    KEY `idx_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------- 文件 -----------------------

DROP TABLE IF EXISTS `file_object`;
CREATE TABLE `file_object` (
    `id`          BIGINT       NOT NULL,
    `bucket`      VARCHAR(64)  NOT NULL,
    `object_key`  VARCHAR(255) NOT NULL,
    `original_name` VARCHAR(255)        DEFAULT NULL,
    `content_type` VARCHAR(128)         DEFAULT NULL,
    `size`        BIGINT       NOT NULL DEFAULT 0,
    `etag`        VARCHAR(128)          DEFAULT NULL,
    `owner_id`    BIGINT                DEFAULT NULL,
    `biz_type`    VARCHAR(64)           DEFAULT NULL COMMENT 'agent/knowledge/avatar/...',
    `biz_id`      VARCHAR(64)           DEFAULT NULL,
    `deleted`     TINYINT      NOT NULL DEFAULT 0,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_bucket_key` (`bucket`, `object_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------- 监控 -----------------------

DROP TABLE IF EXISTS `audit_log`;
CREATE TABLE `audit_log` (
    `id`          BIGINT       NOT NULL,
    `user_id`     BIGINT                DEFAULT NULL,
    `username`    VARCHAR(64)           DEFAULT NULL,
    `module`      VARCHAR(64)           DEFAULT NULL,
    `action`      VARCHAR(64)           DEFAULT NULL,
    `url`         VARCHAR(255)          DEFAULT NULL,
    `method`      VARCHAR(8)            DEFAULT NULL,
    `params`      TEXT                  DEFAULT NULL,
    `result`      TEXT                  DEFAULT NULL,
    `ip`          VARCHAR(64)           DEFAULT NULL,
    `ua`          VARCHAR(255)          DEFAULT NULL,
    `cost_ms`     INT          NOT NULL DEFAULT 0,
    `success`     TINYINT      NOT NULL DEFAULT 1,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_user` (`user_id`),
    KEY `idx_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS `exception_log`;
CREATE TABLE `exception_log` (
    `id`          BIGINT       NOT NULL,
    `service`     VARCHAR(64)  NOT NULL,
    `url`         VARCHAR(255)          DEFAULT NULL,
    `message`     VARCHAR(500)          DEFAULT NULL,
    `stack`       LONGTEXT,
    `create_time` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_service` (`service`),
    KEY `idx_time` (`create_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
