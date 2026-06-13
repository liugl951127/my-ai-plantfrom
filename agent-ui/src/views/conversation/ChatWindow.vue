<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRoute } from 'vue-router'
import { ElCard, ElInput, ElButton, ElEmpty, ElScrollbar, ElTag, ElMessage, ElMessageBox } from 'element-plus'
import { Plus, Search, Delete, ChatLineRound } from '@element-plus/icons-vue'
import SseChat from '@/components/SseChat.vue'
import { conversationApi, type Conversation } from '@/api/conversation'
import { agentApi, type Agent } from '@/api/agent'

const route = useRoute()
const activeId = ref<string | null>((route.params.id as string) || null)
const conversations = ref<Conversation[]>([])
const agents = ref<Agent[]>([])
const search = ref('')
const filteredConversations = ref<Conversation[]>([])

async function loadConversations() {
  try {
    const res = await conversationApi.list({ page: 1, size: 50 })
    conversations.value = res.list
    applyFilter()
  } catch (err) {
    console.warn('[chat-window] load conversations failed', err)
  }
}

async function loadAgents() {
  try {
    const res = await agentApi.list({ page: 1, size: 100, status: 'published' })
    agents.value = res.list
  } catch (err) {
    console.warn('[chat-window] load agents failed', err)
  }
}

function applyFilter() {
  if (!search.value) {
    filteredConversations.value = conversations.value
    return
  }
  const kw = search.value.toLowerCase()
  filteredConversations.value = conversations.value.filter(
    (c) => c.title.toLowerCase().includes(kw) || c.agentName?.toLowerCase().includes(kw),
  )
}

async function createNewConversation() {
  if (!agents.value.length) {
    ElMessage.warning('暂无可用智能体,请先创建并发布一个智能体')
    return
  }
  try {
    const created = await conversationApi.create({ agentId: agents.value[0].id, title: '新对话' })
    conversations.value.unshift(created)
    activeId.value = created.id
    applyFilter()
  } catch (err) {
    console.error('[chat-window] create conversation failed', err)
  }
}

async function removeConversation(c: Conversation) {
  await ElMessageBox.confirm(`确定要删除对话「${c.title}」吗?`, '提示', { type: 'warning' })
  await conversationApi.remove(c.id)
  conversations.value = conversations.value.filter((x) => x.id !== c.id)
  if (activeId.value === c.id) activeId.value = null
  applyFilter()
  ElMessage.success('已删除')
}

function getAgentName(c: Conversation) {
  return c.agentName || agents.value.find((a) => a.id === c.agentId)?.name || '未知智能体'
}

onMounted(() => {
  loadConversations()
  loadAgents()
})
</script>

<template>
  <div class="page-container chat-window">
    <ElCard shadow="never" class="chat-card">
      <div class="chat-layout">
        <aside class="chat-aside">
          <div class="aside-header">
            <ElButton type="primary" :icon="Plus" size="small" @click="createNewConversation">新建对话</ElButton>
          </div>
          <ElInput v-model="search" :prefix-icon="Search" placeholder="搜索对话" clearable
            class="aside-search" @input="applyFilter" />
          <ElScrollbar class="aside-list">
            <div v-for="c in filteredConversations" :key="c.id" class="conversation-item"
              :class="{ active: c.id === activeId }" @click="activeId = c.id">
              <div class="conv-title">
                <ElIcon><ChatLineRound /></ElIcon>
                <span class="title-text">{{ c.title || '新对话' }}</span>
              </div>
              <div class="conv-meta">
                <ElTag size="small" type="info">{{ getAgentName(c) }}</ElTag>
                <span class="conv-time">{{ c.updatedAt }}</span>
                <ElButton link type="danger" size="small" :icon="Delete" class="delete-btn"
                  @click.stop="removeConversation(c)" />
              </div>
            </div>
            <ElEmpty v-if="!filteredConversations.length" description="暂无对话" :image-size="60" />
          </ElScrollbar>
        </aside>

        <main class="chat-main">
          <SseChat v-if="activeId" :conversation-id="activeId" :agent-id="agents[0]?.id" class="chat-host" />
          <div v-else class="chat-placeholder">
            <ElEmpty description="请选择左侧对话或新建对话" />
          </div>
        </main>
      </div>
    </ElCard>
  </div>
</template>

<style scoped lang="scss">
.chat-card {
  height: calc(100vh - 110px);
  :deep(.el-card__body) {
    height: 100%;
    padding: 0;
  }
}
.chat-layout {
  display: grid;
  grid-template-columns: 280px 1fr;
  height: 100%;
}
.chat-aside {
  border-right: 1px solid $border-color;
  display: flex;
  flex-direction: column;
  background: #fafbfc;
}
.aside-header {
  padding: 12px;
  border-bottom: 1px solid $border-color;
}
.aside-search {
  margin: 12px;
  width: calc(100% - 24px);
}
.aside-list {
  flex: 1;
  padding: 0 8px 8px;
}
.conversation-item {
  padding: 10px 12px;
  border-radius: 6px;
  cursor: pointer;
  margin-bottom: 4px;
  transition: background 0.15s;
  &:hover {
    background: #eef2f7;
  }
  &.active {
    background: $primary-color;
    color: #fff;
    .conv-time,
    .title-text {
      color: #fff;
    }
    :deep(.el-tag) {
      background: rgba(255, 255, 255, 0.2);
      border-color: transparent;
      color: #fff;
    }
    .delete-btn {
      color: #fff !important;
    }
  }
}
.conv-title {
  display: flex;
  align-items: center;
  gap: 6px;
  .title-text {
    flex: 1;
    overflow: hidden;
    text-overflow: ellipsis;
    white-space: nowrap;
  }
}
.conv-meta {
  display: flex;
  align-items: center;
  gap: 6px;
  margin-top: 4px;
  font-size: 12px;
  color: $text-secondary;
  .conv-time {
    flex: 1;
  }
  .delete-btn {
    visibility: hidden;
  }
}
.conversation-item:hover .delete-btn {
  visibility: visible;
}
.chat-main {
  display: flex;
  flex-direction: column;
  min-width: 0;
}
.chat-host {
  flex: 1;
  min-height: 0;
}
.chat-placeholder {
  flex: 1;
  display: flex;
  align-items: center;
  justify-content: center;
}

@media (max-width: 900px) {
  .chat-layout {
    grid-template-columns: 1fr;
  }
  .chat-aside {
    max-height: 200px;
  }
}
</style>
