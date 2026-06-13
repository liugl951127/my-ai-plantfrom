<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import {
  ElCard,
  ElButton,
  ElInput,
  ElSelect,
  ElOption,
  ElTable,
  ElTableColumn,
  ElTag,
  ElPagination,
  ElEmpty,
  ElTooltip,
} from 'element-plus'
import { Search, Plus, Edit, VideoPlay, Delete, Document } from '@element-plus/icons-vue'
import { useAgentStore } from '@/stores/agent'
import type { Agent, AgentStatus } from '@/api/agent'

const router = useRouter()
const store = useAgentStore()

const keyword = ref('')
const statusFilter = ref<AgentStatus | ''>('')
const page = ref(1)
const size = ref(10)

async function load() {
  await store.fetchList({
    page: page.value,
    size: size.value,
    keyword: keyword.value || undefined,
    status: (statusFilter.value || undefined) as AgentStatus | undefined,
  })
}

function onSearch() {
  page.value = 1
  load()
}

function onPageChange(p: number) {
  page.value = p
  load()
}

function gotoCreate() {
  router.push('/agents/new')
}

function gotoEdit(agent: Agent) {
  router.push(`/agents/${agent.id}/edit`)
}

function gotoDebug(agent: Agent) {
  router.push(`/agents/${agent.id}/debug`)
}

async function onDelete(agent: Agent) {
  await ElMessageBox.confirm(`确定要删除智能体「${agent.name}」吗?`, '提示', { type: 'warning' })
  await store.remove(agent.id)
  ElMessage.success('已删除')
}

function statusType(status: AgentStatus): 'success' | 'info' | 'warning' {
  switch (status) {
    case 'published':
      return 'success'
    case 'archived':
      return 'warning'
    case 'draft':
    default:
      return 'info'
  }
}

function statusLabel(status: AgentStatus) {
  return { draft: '草稿', published: '已发布', archived: '已归档' }[status] || status
}

onMounted(load)
</script>

<template>
  <div class="page-container">
    <ElCard shadow="never">
      <div class="page-header">
        <h2 class="page-title">智能体管理</h2>
        <ElButton type="primary" :icon="Plus" @click="gotoCreate">新建智能体</ElButton>
      </div>

      <div class="filter-bar">
        <ElInput v-model="keyword" placeholder="搜索名称 / 描述" :prefix-icon="Search" clearable
          class="filter-search" @keyup.enter="onSearch" />
        <ElSelect v-model="statusFilter" placeholder="状态" clearable class="filter-status" @change="onSearch">
          <ElOption label="草稿" value="draft" />
          <ElOption label="已发布" value="published" />
          <ElOption label="已归档" value="archived" />
        </ElSelect>
        <ElButton type="primary" plain @click="onSearch">查询</ElButton>
      </div>

      <ElTable v-loading="store.loading" :data="store.list" stripe>
        <ElTableColumn prop="name" label="名称" min-width="160" />
        <ElTableColumn prop="description" label="描述" min-width="200" show-overflow-tooltip />
        <ElTableColumn label="状态" width="100">
          <template #default="{ row }">
            <ElTag :type="statusType((row as Agent).status)" size="small">
              {{ statusLabel((row as Agent).status) }}
            </ElTag>
          </template>
        </ElTableColumn>
        <ElTableColumn prop="modelId" label="模型" width="160" />
        <ElTableColumn label="工具数" width="80" align="center">
          <template #default="{ row }">{{ (row as Agent).tools?.length || 0 }}</template>
        </ElTableColumn>
        <ElTableColumn prop="updatedAt" label="更新时间" width="180" />
        <ElTableColumn label="操作" width="240" fixed="right">
          <template #default="{ row }">
            <ElTooltip content="编辑" placement="top">
              <ElButton link type="primary" :icon="Edit" @click="gotoEdit(row as Agent)" />
            </ElTooltip>
            <ElTooltip content="调试" placement="top">
              <ElButton link type="success" :icon="VideoPlay" @click="gotoDebug(row as Agent)" />
            </ElTooltip>
            <ElTooltip content="详情" placement="top">
              <ElButton link :icon="Document" @click="gotoEdit(row as Agent)" />
            </ElTooltip>
            <ElTooltip content="删除" placement="top">
              <ElButton link type="danger" :icon="Delete" @click="onDelete(row as Agent)" />
            </ElTooltip>
          </template>
        </ElTableColumn>
        <template #empty>
          <ElEmpty description="暂无智能体,点击右上角创建" />
        </template>
      </ElTable>

      <div class="pagination-wrap">
        <ElPagination v-model:current-page="page" :page-size="size" :total="store.total"
          layout="total, prev, pager, next, jumper" @current-change="onPageChange" />
      </div>
    </ElCard>
  </div>
</template>

<style scoped lang="scss">
.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 16px;
}
.page-title {
  font-size: 18px;
  font-weight: 600;
  margin: 0;
}
.filter-bar {
  display: flex;
  gap: 12px;
  margin-bottom: 16px;
  .filter-search {
    width: 280px;
  }
  .filter-status {
    width: 140px;
  }
}
.pagination-wrap {
  display: flex;
  justify-content: flex-end;
  margin-top: 16px;
}
</style>
