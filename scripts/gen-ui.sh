#!/usr/bin/env bash
# gen-ui.sh — 生成 agent-ui 模块（Vue3 + Vite + TypeScript + Element Plus）
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "${SCRIPT_DIR}/_lib.sh"

init_paths "agent-ui"
log_step "生成 ${MODULE}"

MODULE_DIR="${ROOT_DIR}/${MODULE}"
mkdir -p "${MODULE_DIR}"/{public,src/{api,assets,components,layouts,router,store,utils,views/{auth,system,agent,conversation,workflow,knowledge,tool,file,model,monitor}}}
log_ok "前端目录结构已就绪"

# package.json
cat > "${MODULE_DIR}/package.json" <<'EOF'
{
  "name": "agent-ui",
  "private": true,
  "version": "1.0.0",
  "type": "module",
  "scripts": {
    "dev": "vite",
    "build": "vue-tsc --noEmit && vite build",
    "preview": "vite preview",
    "lint": "eslint . --ext .vue,.ts,.tsx --fix"
  },
  "dependencies": {
    "vue": "^3.4.0",
    "vue-router": "^4.2.5",
    "pinia": "^2.1.7",
    "axios": "^1.6.5",
    "element-plus": "^2.4.4",
    "@element-plus/icons-vue": "^2.3.1",
    "antv-x6": "^2.18.1",
    "echarts": "^5.4.3"
  },
  "devDependencies": {
    "@vitejs/plugin-vue": "^5.0.0",
    "typescript": "^5.3.3",
    "vue-tsc": "^1.8.27",
    "vite": "^5.0.10",
    "@types/node": "^20.10.0",
    "sass": "^1.69.5",
    "unplugin-auto-import": "^0.17.0",
    "unplugin-vue-components": "^0.26.0"
  }
}
EOF
log_ok "已写入 package.json"

# vite.config.ts
cat > "${MODULE_DIR}/vite.config.ts" <<'EOF'
import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import AutoImport from 'unplugin-auto-import/vite'
import Components from 'unplugin-vue-components/vite'
import { ElementPlusResolver } from 'unplugin-vue-components/resolvers'
import path from 'node:path'

export default defineConfig({
  plugins: [
    vue(),
    AutoImport({ resolvers: [ElementPlusResolver()] }),
    Components({ resolvers: [ElementPlusResolver()] })
  ],
  resolve: {
    alias: { '@': path.resolve(__dirname, 'src') }
  },
  server: {
    port: 5173,
    proxy: {
      '/api': {
        target: 'http://127.0.0.1:9001',
        changeOrigin: true
      }
    }
  },
  build: { outDir: 'dist', sourcemap: false }
})
EOF
log_ok "已写入 vite.config.ts"

# tsconfig.json
cat > "${MODULE_DIR}/tsconfig.json" <<'EOF'
{
  "compilerOptions": {
    "target": "ES2020",
    "useDefineForClassFields": true,
    "module": "ESNext",
    "moduleResolution": "Bundler",
    "strict": true,
    "jsx": "preserve",
    "sourceMap": true,
    "resolveJsonModule": true,
    "esModuleInterop": true,
    "lib": ["ES2020", "DOM", "DOM.Iterable"],
    "skipLibCheck": true,
    "noEmit": true,
    "baseUrl": ".",
    "paths": { "@/*": ["src/*"] }
  },
  "include": ["src/**/*.ts", "src/**/*.tsx", "src/**/*.vue", "vite.config.ts"]
}
EOF
log_ok "已写入 tsconfig.json"

# index.html
cat > "${MODULE_DIR}/index.html" <<'EOF'
<!doctype html>
<html lang="zh-CN">
  <head>
    <meta charset="UTF-8" />
    <link rel="icon" type="image/svg+xml" href="/vite.svg" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>My AI Platform Console</title>
  </head>
  <body>
    <div id="app"></div>
    <script type="module" src="/src/main.ts"></script>
  </body>
</html>
EOF
log_ok "已写入 index.html"

# main.ts
mkdir -p "${MODULE_DIR}/src"
cat > "${MODULE_DIR}/src/main.ts" <<'EOF'
import { createApp } from 'vue'
import { createPinia } from 'pinia'
import ElementPlus from 'element-plus'
import 'element-plus/dist/index.css'
import App from './App.vue'
import router from './router'

const app = createApp(App)
app.use(createPinia())
app.use(router)
app.use(ElementPlus)
app.mount('#app')
EOF
log_ok "已写入 main.ts"

# App.vue
cat > "${MODULE_DIR}/src/App.vue" <<'EOF'
<template>
  <router-view />
</template>

<script setup lang="ts">
</script>

<style>
html, body, #app { height: 100%; margin: 0; padding: 0; }
</style>
EOF
log_ok "已写入 App.vue"

# router
cat > "${MODULE_DIR}/src/router/index.ts" <<'EOF'
import { createRouter, createWebHistory, RouteRecordRaw } from 'vue-router'

const routes: RouteRecordRaw[] = [
  { path: '/', name: 'Home', component: () => import('@/views/Home.vue') },
  { path: '/agent', name: 'Agent', component: () => import('@/views/agent/AgentList.vue') },
  { path: '/conversation', name: 'Conversation', component: () => import('@/views/conversation/ConversationList.vue') },
  { path: '/workflow', name: 'Workflow', component: () => import('@/views/workflow/WorkflowList.vue') },
  { path: '/knowledge', name: 'Knowledge', component: () => import('@/views/knowledge/KnowledgeList.vue') },
  { path: '/system', name: 'System', component: () => import('@/views/system/UserList.vue') }
]

export default createRouter({ history: createWebHistory(), routes })
EOF
log_ok "已写入 router/index.ts"

# API client
cat > "${MODULE_DIR}/src/api/http.ts" <<'EOF'
import axios from 'axios'

export const http = axios.create({
  baseURL: '/api',
  timeout: 30000
})

http.interceptors.request.use((cfg) => {
  const token = localStorage.getItem('access_token')
  if (token && cfg.headers) cfg.headers.Authorization = `Bearer ${token}`
  return cfg
})

http.interceptors.response.use(
  (r) => r.data,
  (err) => Promise.reject(err)
)
EOF
log_ok "已写入 api/http.ts"

# Home
cat > "${MODULE_DIR}/src/views/Home.vue" <<'EOF'
<template>
  <el-container>
    <el-header><h2>My AI Platform Console</h2></el-header>
    <el-main>
      <el-row :gutter="16">
        <el-col :span="6"><el-card>Agents</el-card></el-col>
        <el-col :span="6"><el-card>Conversations</el-card></el-col>
        <el-col :span="6"><el-card>Workflows</el-card></el-col>
        <el-col :span="6"><el-card>Knowledge</el-card></el-col>
      </el-row>
    </el-main>
  </el-container>
</template>
<script setup lang="ts"></script>
EOF
log_ok "已写入 views/Home.vue"

# 占位 view
for view in auth/Login system/UserList agent/AgentList conversation/ConversationList workflow/WorkflowList knowledge/KnowledgeList tool/ToolList file/FileList model/ModelList monitor/MonitorList; do
    cat > "${MODULE_DIR}/src/views/${view}.vue" <<EOF
<template>
  <div class="page">
    <h2>${view##*/}</h2>
    <p>TODO: 实现 ${view##*/} 页面</p>
  </div>
</template>
<script setup lang="ts"></script>
<style scoped>.page { padding: 16px; }</style>
EOF
done
log_ok "已写入 10 个占位 view"

# README
cat > "${MODULE_DIR}/README.md" <<'EOF'
# agent-ui

Vue3 + Vite + TypeScript + Element Plus 前端。

## 开发
```bash
npm install
npm run dev
```

## 构建
```bash
npm run build
```

## 默认端口
- Dev: 5173
- 后端代理: /api → http://127.0.0.1:9001
EOF
log_ok "已写入 README.md"

log_ok "模块 ${MODULE} 生成完成 ✓"
log_info "下一步:"
log_info "  1) cd ${MODULE}"
log_info "  2) npm install"
log_info "  3) npm run dev   (端口 5173)"
log_info "  4) npm run build (产物在 dist/)"
