#!/usr/bin/env bash
# init-db.sh — 用 mysql 客户端执行 sql/init.sql 和 sql/seed.sql
# 参数（环境变量，缺省值见下）:
#   MYSQL_HOST, MYSQL_PORT, MYSQL_USER, MYSQL_PASSWORD
set -e

GREEN='\033[32m'
RED='\033[31m'
YELLOW='\033[33m'
CYAN='\033[36m'
RESET='\033[0m'

log_info() { printf "${CYAN}[INFO]${RESET} %s\n" "$*"; }
log_ok()   { printf "${GREEN}[ OK ]${RESET} %s\n" "$*"; }
log_warn() { printf "${YELLOW}[WARN]${RESET} %s\n" "$*"; }
log_err()  { printf "${RED}[FAIL]${RESET} %s\n" "$*" >&2; }

HOST="${MYSQL_HOST:-127.0.0.1}"
PORT="${MYSQL_PORT:-3306}"
USER="${MYSQL_USER:-root}"
PASSWORD="${MYSQL_PASSWORD:-root}"
DB="${MYSQL_DB:-agent_platform}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
SQL_DIR="${ROOT_DIR}/sql"

log_info "目标: ${USER}@${HOST}:${PORT}/${DB}"

# 检测 mysql 客户端
if ! command -v mysql >/dev/null 2>&1; then
    log_err "未找到 mysql 客户端，请先安装 mysql-client"
    log_info "  macOS:  brew install mysql-client"
    log_info "  Ubuntu: apt-get install -y default-mysql-client"
    log_info "  Alpine: apk add mysql-client"
    exit 1
fi

# 创建 sql 目录与占位文件
mkdir -p "${SQL_DIR}"
if [ ! -f "${SQL_DIR}/init.sql" ]; then
    log_warn "${SQL_DIR}/init.sql 不存在，生成空文件"
    cat > "${SQL_DIR}/init.sql" <<'EOF'
-- init.sql
CREATE DATABASE IF NOT EXISTS agent_platform DEFAULT CHARACTER SET utf8mb4;
USE agent_platform;

-- 用户/角色/权限
CREATE TABLE IF NOT EXISTS sys_user (
    id BIGINT PRIMARY KEY,
    username VARCHAR(64) NOT NULL UNIQUE,
    password VARCHAR(128) NOT NULL,
    nickname VARCHAR(64),
    email VARCHAR(128),
    phone VARCHAR(32),
    org_id BIGINT,
    status INT DEFAULT 1,
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted INT DEFAULT 0
);

-- 智能体
CREATE TABLE IF NOT EXISTS agt_agent (
    id BIGINT PRIMARY KEY,
    code VARCHAR(64) UNIQUE,
    name VARCHAR(128),
    description TEXT,
    avatar VARCHAR(256),
    system_prompt TEXT,
    model_code VARCHAR(64),
    knowledge_base_id BIGINT,
    tools TEXT,
    status VARCHAR(16),
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted INT DEFAULT 0
);

-- 对话
CREATE TABLE IF NOT EXISTS agt_conversation (
    id BIGINT PRIMARY KEY,
    title VARCHAR(256),
    user_id BIGINT,
    agent_id BIGINT,
    status VARCHAR(16),
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted INT DEFAULT 0
);

CREATE TABLE IF NOT EXISTS agt_message (
    id BIGINT PRIMARY KEY,
    conversation_id BIGINT,
    role VARCHAR(16),
    content MEDIUMTEXT,
    tool_call_id VARCHAR(64),
    tokens BIGINT,
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    deleted INT DEFAULT 0
);

-- 工作流
CREATE TABLE IF NOT EXISTS wkf_workflow (
    id BIGINT PRIMARY KEY,
    name VARCHAR(128),
    description TEXT,
    dag_json MEDIUMTEXT,
    status VARCHAR(16),
    version BIGINT,
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted INT DEFAULT 0
);

CREATE TABLE IF NOT EXISTS wkf_execution (
    id BIGINT PRIMARY KEY,
    workflow_id BIGINT,
    status VARCHAR(16),
    context_json MEDIUMTEXT,
    start_time DATETIME,
    end_time DATETIME
);

-- 知识库
CREATE TABLE IF NOT EXISTS kn_document (
    id BIGINT PRIMARY KEY,
    knowledge_base_id BIGINT,
    title VARCHAR(256),
    source VARCHAR(256),
    content MEDIUMTEXT,
    status VARCHAR(16),
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    deleted INT DEFAULT 0
);

CREATE TABLE IF NOT EXISTS kn_chunk (
    id BIGINT PRIMARY KEY,
    document_id BIGINT,
    seq INT,
    text MEDIUMTEXT,
    vector_id VARCHAR(64)
);

-- 模型
CREATE TABLE IF NOT EXISTS mdl_model (
    id BIGINT PRIMARY KEY,
    code VARCHAR(64) UNIQUE,
    provider VARCHAR(64),
    name VARCHAR(128),
    api_base VARCHAR(256),
    api_key VARCHAR(256),
    price_input BIGINT,
    price_output BIGINT,
    status INT
);

-- 工具
CREATE TABLE IF NOT EXISTS tool_plugin (
    id BIGINT PRIMARY KEY,
    code VARCHAR(64) UNIQUE,
    name VARCHAR(128),
    description TEXT,
    schema MEDIUMTEXT,
    impl VARCHAR(256),
    type VARCHAR(16),
    status INT,
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    deleted INT DEFAULT 0
);

CREATE TABLE IF NOT EXISTS tool_invocation_log (
    id BIGINT PRIMARY KEY,
    plugin_id BIGINT,
    user_id BIGINT,
    args MEDIUMTEXT,
    result MEDIUMTEXT,
    success INT,
    cost_ms BIGINT,
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 文件
CREATE TABLE IF NOT EXISTS file_object (
    id BIGINT PRIMARY KEY,
    name VARCHAR(256),
    original_name VARCHAR(256),
    content_type VARCHAR(128),
    size BIGINT,
    bucket VARCHAR(64),
    object_key VARCHAR(256),
    url VARCHAR(512),
    biz_type VARCHAR(32),
    sha256 VARCHAR(64),
    uploader_id BIGINT,
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    deleted INT DEFAULT 0
);

-- 审计
CREATE TABLE IF NOT EXISTS monitor_audit_log (
    id BIGINT PRIMARY KEY,
    user_id BIGINT,
    action VARCHAR(64),
    resource VARCHAR(128),
    ip VARCHAR(64),
    user_agent VARCHAR(256),
    detail MEDIUMTEXT,
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP
);
EOF
    log_ok "已生成 ${SQL_DIR}/init.sql"
fi

if [ ! -f "${SQL_DIR}/seed.sql" ]; then
    log_warn "${SQL_DIR}/seed.sql 不存在，生成空种子"
    cat > "${SQL_DIR}/seed.sql" <<'EOF'
-- seed.sql (示例种子数据)
USE agent_platform;
INSERT INTO sys_user (id, username, password, nickname, status)
VALUES (1, 'admin', '$2a$10$placeholder', '系统管理员', 1)
ON DUPLICATE KEY UPDATE nickname = VALUES(nickname);
EOF
    log_ok "已生成 ${SQL_DIR}/seed.sql"
fi

# 等待 MySQL 就绪
log_info "等待 MySQL 就绪 ..."
for i in $(seq 1 30); do
    if mysql -h "${HOST}" -P "${PORT}" -u "${USER}" -p"${PASSWORD}" -e "SELECT 1" >/dev/null 2>&1; then
        log_ok "MySQL 已就绪 (尝试 ${i})"
        break
    fi
    if [ "${i}" = "30" ]; then
        log_err "MySQL 在 30 次尝试后仍不可达"
        exit 1
    fi
    sleep 2
done

# 执行 init.sql
log_info "执行 init.sql ..."
mysql -h "${HOST}" -P "${PORT}" -u "${USER}" -p"${PASSWORD}" < "${SQL_DIR}/init.sql"
log_ok "init.sql 执行完成"

# 执行 seed.sql
log_info "执行 seed.sql ..."
mysql -h "${HOST}" -P "${PORT}" -u "${USER}" -p"${PASSWORD}" < "${SQL_DIR}/seed.sql"
log_ok "seed.sql 执行完成"

log_ok "数据库初始化完成 ✓"
log_info "下一步: ./scripts/start-all.sh"
