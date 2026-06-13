#!/usr/bin/env bash
# build-all.sh — 全量构建：后端 mvn clean package -DskipTests；前端 npm run build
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

# ---------- 后端 ----------
log_step "1/2 后端: mvn clean package -DskipTests"
if command -v mvn >/dev/null 2>&1; then
    mvn clean package -DskipTests
    log_ok "后端构建完成"
else
    log_err "未找到 mvn，跳过"
    exit 1
fi

# ---------- 前端 ----------
log_step "2/2 前端: agent-ui"
UI_DIR="${ROOT_DIR}/agent-ui"
if [ -d "${UI_DIR}" ]; then
    pushd "${UI_DIR}" >/dev/null
    if [ ! -d "node_modules" ]; then
        log_info "node_modules 不存在，执行 npm install"
        if command -v npm >/dev/null 2>&1; then
            npm install
        else
            log_err "未找到 npm，跳过前端构建"
            popd >/dev/null
            exit 0
        fi
    fi
    if command -v npm >/dev/null 2>&1; then
        npm run build
        log_ok "前端构建完成: ${UI_DIR}/dist"
    else
        log_warn "未找到 npm，跳过前端构建"
    fi
    popd >/dev/null
else
    log_warn "${UI_DIR} 不存在，跳过前端构建（先运行 gen-all.sh）"
fi

log_ok "全量构建完成 ✓"
log_info "产物:"
log_info "  - 后端: */target/*.jar"
log_info "  - 前端: agent-ui/dist/"
