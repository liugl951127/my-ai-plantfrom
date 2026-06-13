#!/usr/bin/env bash
# install-all.sh — 检查 jdk17 / mvn 3.9 / node 20 / docker 是否安装
# 不安装，只检查 + 给出安装提示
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

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 版本提取（兼容多种输出格式）
ver_of_java()  { java -version 2>&1 | head -1 | sed -E 's/.*"([0-9]+(\.[0-9]+)*).*/\1/'; }
ver_of_mvn()   { mvn -v 2>/dev/null | head -1 | awk '{print $3}'; }
ver_of_node()  { node -v 2>/dev/null | sed 's/^v//'; }
ver_of_npm()   { npm -v 2>/dev/null; }
ver_of_docker(){ docker --version 2>/dev/null | sed -E 's/.* ([0-9]+(\.[0-9]+)+).*/\1/'; }
ver_of_dcomp() { docker compose version 2>/dev/null | awk '{print $NF}'; }

# 版本比较：ver_ge A B → A>=B 返回 0
ver_ge() {
    [ "$1" = "$(printf '%s\n%s' "$1" "$2" | sort -V | tail -1)" ]
}

REQUIRED_JAVA="17"
REQUIRED_MVN="3.9"
REQUIRED_NODE="20"

FAIL=0

# ---------- JDK 17 ----------
log_info "检查 JDK 17 ..."
if command -v java >/dev/null 2>&1; then
    JV="$(ver_of_java)"
    if ver_ge "${JV}" "${REQUIRED_JAVA}"; then
        log_ok "JDK ${JV} (>=${REQUIRED_JAVA})"
    else
        log_err "JDK ${JV} 过旧，需要 >= ${REQUIRED_JAVA}"
        FAIL=1
    fi
else
    log_err "未找到 java"
    FAIL=1
fi

if [ "${FAIL}" = "1" ]; then
    log_info "  安装提示:"
    log_info "    macOS:  brew install openjdk@17   &&  export JAVA_HOME=\$(brew --prefix openjdk@17)"
    log_info "    Ubuntu: sudo apt-get install -y openjdk-17-jdk"
    log_info "    通用:   https://adoptium.net/"
fi

# ---------- Maven 3.9 ----------
log_info "检查 Maven 3.9 ..."
if command -v mvn >/dev/null 2>&1; then
    MV="$(ver_of_mvn)"
    if ver_ge "${MV}" "${REQUIRED_MVN}"; then
        log_ok "Maven ${MV} (>=${REQUIRED_MVN})"
    else
        log_err "Maven ${MV} 过旧，需要 >= ${REQUIRED_MVN}"
        FAIL=1
    fi
else
    log_err "未找到 mvn"
    FAIL=1
fi

if ! command -v mvn >/dev/null 2>&1 || [ "${FAIL}" = "1" ]; then
    log_info "  安装提示:"
    log_info "    macOS:  brew install maven"
    log_info "    Ubuntu: sudo apt-get install -y maven"
    log_info "    通用:   https://maven.apache.org/download.cgi"
fi

# ---------- Node 20 ----------
log_info "检查 Node.js 20 ..."
if command -v node >/dev/null 2>&1; then
    NV="$(ver_of_node)"
    if ver_ge "${NV}" "${REQUIRED_NODE}"; then
        log_ok "Node.js ${NV} (>=${REQUIRED_NODE})"
    else
        log_err "Node.js ${NV} 过旧，需要 >= ${REQUIRED_NODE}"
        FAIL=1
    fi
else
    log_err "未找到 node"
    FAIL=1
fi

if ! command -v node >/dev/null 2>&1; then
    log_info "  安装提示:"
    log_info "    macOS:  brew install node@20"
    log_info "    Ubuntu: curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash - && sudo apt-get install -y nodejs"
    log_info "    通用:   https://nodejs.org/"
fi

# npm 是 node 自带
if command -v npm >/dev/null 2>&1; then
    log_ok "npm $(ver_of_npm)"
fi

# ---------- Docker ----------
log_info "检查 Docker ..."
if command -v docker >/dev/null 2>&1; then
    DV="$(ver_of_docker)"
    log_ok "Docker ${DV}"
    if docker compose version >/dev/null 2>&1; then
        log_ok "Docker Compose $(ver_of_dcomp) (plugin v2)"
    else
        if command -v docker-compose >/dev/null 2>&1; then
            log_warn "未检测到 docker compose v2 插件，但有 docker-compose（旧版 v1）"
        else
            log_warn "未检测到 docker compose，可补装："
            log_info "    https://docs.docker.com/compose/install/"
        fi
    fi
else
    log_warn "未找到 docker（基础设施无法启动）"
    log_info "  安装提示:"
    log_info "    macOS:  brew install --cask docker"
    log_info "    Ubuntu: https://docs.docker.com/engine/install/ubuntu/"
    log_info "    通用:   https://www.docker.com/get-started"
fi

# ---------- 总结 ----------
echo ""
if [ "${FAIL}" = "0" ]; then
    log_ok "所有依赖满足 ✓"
    log_info "可执行: ./scripts/gen-all.sh && ./scripts/start-all.sh"
    exit 0
else
    log_err "部分依赖缺失，请按上述提示安装"
    exit 1
fi
