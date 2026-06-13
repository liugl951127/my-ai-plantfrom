#!/usr/bin/env bash
# start-all.sh — 一键启动所有基础设施 + 后端服务
#   1) docker-compose up -d  mysql/redis/es/nacos
#   2) 等待 nacos 健康
#   3) 顺序启动各服务 (mvn spring-boot:run)
#
# 环境变量:
#   STOP_CMD        自定义停止命令（默认 docker-compose down + kill 后端）
#   BACKEND_SKIP    跳过启动后端 (仅起基础设施): 1
#   MODULES_TO_RUN  指定启动的模块 (空格分隔)，缺省全部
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

NACOS_URL="http://${NACOS_HOST:-127.0.0.1}:${NACOS_PORT:-8848}"
NACOS_HEALTH="${NACOS_URL}/actuator/health"

# ---------- 1. 基础设施 ----------
log_step "1/3 启动基础设施 (mysql / redis / es / nacos)"
if command -v docker >/dev/null 2>&1 && [ -f "docker-compose.yml" ]; then
    docker compose up -d
    log_ok "docker compose 启动完成"
else
    log_warn "未找到 docker 或 docker-compose.yml，跳过基础设施"
fi

# ---------- 2. 等待 nacos 健康 ----------
log_step "2/3 等待 Nacos 健康: ${NACOS_HEALTH}"
for i in $(seq 1 60); do
    if curl -sf -m 3 "${NACOS_HEALTH}" >/dev/null 2>&1; then
        log_ok "Nacos 已健康 (尝试 ${i})"
        break
    fi
    if [ "${i}" = "60" ]; then
        log_err "Nacos 60 次健康检查未通过"
        log_info "可手动: curl ${NACOS_HEALTH}"
        exit 1
    fi
    sleep 3
done

# ---------- 3. 启动各服务 ----------
if [ "${BACKEND_SKIP:-0}" = "1" ]; then
    log_warn "BACKEND_SKIP=1，跳过后端启动"
    log_ok "基础设施启动完成 ✓"
    exit 0
fi

log_step "3/3 启动后端服务 (mvn spring-boot:run)"

if [ -n "${MODULES_TO_RUN:-}" ]; then
    # shellcheck disable=SC2206
    MODULES=(${MODULES_TO_RUN})
else
    MODULES=(
        agent-gateway
        agent-auth
        agent-system
        agent-model
        agent-agent
        agent-conversation
        agent-workflow
        agent-knowledge
        agent-tool
        agent-file
        agent-monitor
    )
fi

mkdir -p "${ROOT_DIR}/logs"

# 检查 mvn
if ! command -v mvn >/dev/null 2>&1; then
    log_err "未找到 mvn，请先安装 Maven 3.9+"
    exit 1
fi

PIDS=()
for m in "${MODULES[@]}"; do
    log_info "启动 ${m} ..."
    if [ ! -d "${m}" ]; then
        log_warn "模块 ${m} 不存在，跳过（请先运行 gen-all.sh）"
        continue
    fi
    nohup mvn -pl "${m}" -am spring-boot:run \
        > "${ROOT_DIR}/logs/${m}.log" 2>&1 &
    PIDS+=("$!")
    log_ok "  PID=$!  日志: logs/${m}.log"
    sleep 2
done

cat > "${ROOT_DIR}/.start-all.pids" <<EOF
${PIDS[*]}
EOF
log_ok "已写入 .start-all.pids"

# 写一份默认停止脚本
cat > "${ROOT_DIR}/.stop-all.sh" <<'STOP_EOF'
#!/usr/bin/env bash
# 停止 start-all.sh 启动的后端进程 + docker compose
set +e
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "${ROOT_DIR}/.start-all.pids" ]; then
    for pid in $(cat "${ROOT_DIR}/.start-all.pids"); do
        kill "${pid}" 2>/dev/null || true
    done
    rm -f "${ROOT_DIR}/.start-all.pids"
fi
(cd "${ROOT_DIR}" && docker compose down 2>/dev/null) || true
echo "stopped"
STOP_EOF
chmod +x "${ROOT_DIR}/.stop-all.sh"
log_ok "已写入 .stop-all.sh"

cat <<EOF

${GREEN}============================================${RESET}
${GREEN} 启动完成 ✓${RESET}
${GREEN}============================================${RESET}

查看日志:
  tail -f ${ROOT_DIR}/logs/<module>.log

停止所有:
  默认: ${ROOT_DIR}/.stop-all.sh
  自定义: ${STOP_CMD:-未提供 STOP_CMD 环境变量}

EOF
log_ok "完成"
