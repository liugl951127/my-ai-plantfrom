#!/usr/bin/env bash
# dev.sh — 启动开发环境
#   1) docker-compose up nacos mysql redis es
#   2) 并行启动后端 + 前端 dev server
set -e

GREEN='\033[32m'
RED='\033[31m'
YELLOW='\033[33m'
CYAN='\033[36m'
BLUE='\033[34m'
RESET='\033[0m'

log_info() { printf "${CYAN}[INFO]${RESET} %s\n" "$*"; }
log_ok()   { printf "${GREEN}[ OK ]${RESET} %s\n" "$*"; }
log_warn() { printf "${YELLOW}[WARN]${RESET} %s\n" "$*"; }
log_err()  { printf "${RED}[FAIL]${RESET} %s\n" "$*" >&2; }
log_step() { printf "\n${BLUE}==>%s${RESET}\n" " $*"; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${ROOT_DIR}"

# ---------- 1. 基础设施 ----------
log_step "1/3 启动基础设施 (nacos / mysql / redis / es)"
if command -v docker >/dev/null 2>&1 && [ -f "docker-compose.yml" ]; then
    docker compose up -d nacos mysql redis elasticsearch
    log_ok "基础设施已启动"
else
    log_warn "未找到 docker / docker-compose.yml，跳过"
fi

# ---------- 2. 等待 nacos ----------
log_step "2/3 等待 Nacos"
NACOS_URL="http://${NACOS_HOST:-127.0.0.1}:${NACOS_PORT:-8848}/actuator/health"
for i in $(seq 1 60); do
    if curl -sf -m 3 "${NACOS_URL}" >/dev/null 2>&1; then
        log_ok "Nacos 已就绪 (尝试 ${i})"
        break
    fi
    if [ "${i}" = "60" ]; then
        log_warn "Nacos 未就绪，继续尝试启动应用"
    fi
    sleep 3
done

# ---------- 3. 并行启动 ----------
log_step "3/3 并行启动后端 + 前端"
mkdir -p "${ROOT_DIR}/logs"
PIDS=()

# 后端
BACKEND_MODULES=${BACKEND_MODULES:-"agent-gateway agent-auth agent-system agent-model agent-agent agent-conversation agent-workflow agent-knowledge agent-tool agent-file agent-monitor"}

if command -v mvn >/dev/null 2>&1; then
    for m in ${BACKEND_MODULES}; do
        if [ ! -d "${m}" ]; then
            log_warn "模块 ${m} 不存在，跳过"
            continue
        fi
        log_info "启动后端 ${m}"
        (cd "${ROOT_DIR}" && mvn -pl "${m}" -am spring-boot:run > "${ROOT_DIR}/logs/dev-${m}.log" 2>&1) &
        PIDS+=("$!")
        sleep 1
    done
    log_ok "已并行启动 ${#PIDS[@]} 个后端进程"
else
    log_warn "未找到 mvn，跳过后端"
fi

# 前端
UI_DIR="${ROOT_DIR}/agent-ui"
if [ -d "${UI_DIR}" ] && command -v npm >/dev/null 2>&1; then
    log_info "启动前端 dev server"
    (cd "${UI_DIR}" && [ ! -d node_modules ] && npm install; npm run dev > "${ROOT_DIR}/logs/dev-ui.log" 2>&1) &
    PIDS+=("$!")
    log_ok "前端 dev server 已启动 (PID=$!)"
else
    log_warn "agent-ui 不存在或缺少 npm，跳过"
fi

cat <<EOF

${GREEN}============================================${RESET}
${GREEN} 开发环境已启动 ✓${RESET}
${GREEN}============================================${RESET}
PIDs: ${PIDS[*]}

查看日志: tail -f ${ROOT_DIR}/logs/dev-*.log
停止: kill ${PIDS[*]}
${RESET}
EOF

# 等待所有后台进程
wait
