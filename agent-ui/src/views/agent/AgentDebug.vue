<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElCard, ElButton, ElEmpty, ElTag } from 'element-plus'
import { ArrowLeft, Refresh } from '@element-plus/icons-vue'
import SseChat from '@/components/SseChat.vue'
import { useAgentStore } from '@/stores/agent'

const route = useRoute()
const router = useRouter()
const store = useAgentStore()

const id = ref<string>(route.params.id as string)

async function loadAgent() {
  try {
    await store.fetchDetail(id.value)
  } catch (err) {
    console.error('[agent-debug] load failed', err)
  }
}

function goBack() {
  router.push('/agents')
}

onMounted(loadAgent)
</script>

<template>
  <div class="page-container agent-debug">
    <div class="page-header">
      <ElButton :icon="ArrowLeft" text @click="goBack">返回列表</ElButton>
      <h2 class="page-title">调试智能体</h2>
      <div class="header-meta">
        <template v-if="store.current">
          <ElTag size="small" type="info">模型: {{ store.current.modelId }}</ElTag>
          <ElTag size="small">{{ store.current.tools?.length || 0 }} 工具</ElTag>
          <ElTag size="small">{{ store.current.knowledgeBaseIds?.length || 0 }} 知识库</ElTag>
          <ElButton :icon="Refresh" text @click="loadAgent">刷新</ElButton>
        </template>
      </div>
    </div>

    <div class="debug-grid">
      <ElCard shadow="never" class="info-card">
        <template #header>
          <div class="card-title">智能体信息</div>
        </template>
        <template v-if="store.current">
          <div class="info-row">
            <span class="info-label">名称</span>
            <span class="info-value">{{ store.current.name }}</span>
          </div>
          <div class="info-row">
            <span class="info-label">描述</span>
            <span class="info-value">{{ store.current.description || '-' }}</span>
          </div>
          <div class="info-row">
            <span class="info-label">系统 Prompt</span>
            <pre class="prompt-block">{{ store.current.systemPrompt }}</pre>
          </div>
          <div class="info-row">
            <span class="info-label">可用工具</span>
            <span class="info-value">
              <ElTag v-for="t in store.current.tools" :key="t" size="small" class="info-tag" type="success">
                {{ t }}
              </ElTag>
              <span v-if="!store.current.tools?.length" class="empty-hint">无</span>
            </span>
          </div>
        </template>
        <ElEmpty v-else description="加载中..." :image-size="80" />
      </ElCard>

      <ElCard shadow="never" class="chat-card">
        <template #header>
          <div class="card-title">对话调试</div>
        </template>
        <SseChat v-if="id" :agent-id="id" :system-prompt="store.current?.systemPrompt" class="chat-host" />
      </ElCard>
    </div>
  </div>
</template>

<style scoped lang="scss">
.page-header {
  display: flex;
  align-items: center;
  gap: 16px;
  margin-bottom: 16px;
}
.page-title {
  font-size: 18px;
  font-weight: 600;
  margin: 0;
  flex: 1;
}
.header-meta {
  display: flex;
  gap: 8px;
  align-items: center;
}
.debug-grid {
  display: grid;
  grid-template-columns: 360px 1fr;
  gap: 16px;
  height: calc(100vh - 180px);
}
.info-card {
  overflow: auto;
}
.info-row {
  margin-bottom: 12px;
  .info-label {
    display: block;
    font-size: 12px;
    color: $text-secondary;
    margin-bottom: 4px;
  }
  .info-value {
    color: $text-primary;
  }
  .prompt-block {
    background: $bg-color;
    border: 1px solid $border-color;
    border-radius: 4px;
    padding: 8px 10px;
    font-size: 12px;
    white-space: pre-wrap;
    word-break: break-word;
    max-height: 200px;
    overflow: auto;
    margin: 0;
  }
  .info-tag {
    margin-right: 4px;
    margin-bottom: 4px;
  }
  .empty-hint {
    color: $text-secondary;
    font-size: 12px;
  }
}
.chat-card {
  display: flex;
  flex-direction: column;
  :deep(.el-card__body) {
    flex: 1;
    display: flex;
    flex-direction: column;
    padding: 0;
  }
}
.chat-host {
  flex: 1;
  min-height: 0;
}

@media (max-width: 900px) {
  .debug-grid {
    grid-template-columns: 1fr;
    height: auto;
  }
}
</style>
