<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import {
  ElCard,
  ElButton,
  ElInput,
  ElTable,
  ElTableColumn,
  ElTag,
  ElEmpty,
  ElPagination,
} from 'element-plus'
import { Plus, Search, Edit, VideoPlay, Delete } from '@element-plus/icons-vue'
import { workflowApi, type Workflow, type WorkflowStatus } from '@/api/workflow'

const router = useRouter()
const list = ref<Workflow[]>([])
const total = ref(0)
const loading = ref(false)
const page = ref(1)
const size = ref(10)
const keyword = ref('')

async function load() {
  loading.value = true
  try {
    const res = await workflowApi.list({
      page: page.value,
      size: size.value,
      keyword: keyword.value || undefined,
    })
    list.value = res.list
    total.value = res.total
  } catch (err) {
    console.warn('[workflow-list] load failed', err)
  } finally {
    loading.value = false
  }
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
  router.push('/workflows/new')
}

function gotoDesign(wf: Workflow) {
  router.push(`/workflows/${wf.id}`)
}

async function onDelete(wf: Workflow) {
  await ElMessageBox.confirm(`确定要删除工作流「${wf.name}」吗?`, '提示', { type: 'warning' })
  await workflowApi.remove(wf.id)
  ElMessage.success('已删除')
  load()
}

async function onRun(wf: Workflow) {
  try {
    const res = await workflowApi.run(wf.id, { input: 'hello' })
    ElMessage.success(`已提交运行,任务 ID: ${res.runId}`)
  } catch (err) {
    console.error('[workflow-list] run failed', err)
  }
}

function statusType(s: WorkflowStatus): 'info' | 'success' | 'warning' {
  return { draft: 'info', published: 'success', archived: 'warning' }[s] as
    | 'info'
    | 'success'
    | 'warning'
}

function statusLabel(s: WorkflowStatus) {
  return { draft: '草稿', published: '已发布', archived: '已归档' }[s] || s
}

onMounted(load)
</script>

<template>
  <div class="page-container">
    <ElCard shadow="never">
      <div class="page-header">
        <h2 class="page-title">工作流管理</h2>
        <ElButton type="primary" :icon="Plus" @click="gotoCreate">新建工作流</ElButton>
      </div>

      <div class="filter-bar">
        <ElInput v-model="keyword" placeholder="搜索工作流" :prefix-icon="Search" clearable
          class="filter-search" @keyup.enter="onSearch" />
        <ElButton type="primary" plain @click="onSearch">查询</ElButton>
      </div>

      <ElTable v-loading="loading" :data="list" stripe>
        <ElTableColumn prop="name" label="名称" min-width="180" />
        <ElTableColumn prop="description" label="描述" min-width="200" show-overflow-tooltip />
        <ElTableColumn label="状态" width="100">
          <template #default="{ row }">
            <ElTag :type="statusType((row as Workflow).status)" size="small">
              {{ statusLabel((row as Workflow).status) }}
            </ElTag>
          </template>
        </ElTableColumn>
        <ElTableColumn label="节点数" width="80" align="center">
          <template #default="{ row }">{{ (row as Workflow).nodes?.length || 0 }}</template>
        </ElTableColumn>
        <ElTableColumn prop="version" label="版本" width="80" />
        <ElTableColumn prop="updatedAt" label="更新时间" width="180" />
        <ElTableColumn label="操作" width="220" fixed="right">
          <template #default="{ row }">
            <ElButton link type="primary" :icon="Edit" @click="gotoDesign(row as Workflow)">设计</ElButton>
            <ElButton link type="success" :icon="VideoPlay" @click="onRun(row as Workflow)">运行</ElButton>
            <ElButton link type="danger" :icon="Delete" @click="onDelete(row as Workflow)" />
          </template>
        </ElTableColumn>
        <template #empty>
          <ElEmpty description="暂无工作流" />
        </template>
      </ElTable>

      <div class="pagination-wrap">
        <ElPagination v-model:current-page="page" :page-size="size" :total="total"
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
}
.pagination-wrap {
  display: flex;
  justify-content: flex-end;
  margin-top: 16px;
}
</style>
