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
  ElPagination,
  ElEmpty,
  ElDialog,
  ElForm,
  ElFormItem,
  ElSelect,
  ElOption,
} from 'element-plus'
import { Plus, Search, Folder, Delete, View } from '@element-plus/icons-vue'
import { knowledgeApi, type KnowledgeBase, type KnowledgeStatus } from '@/api/knowledge'
import { modelApi, type ModelConfig } from '@/api/model'

const router = useRouter()
const list = ref<KnowledgeBase[]>([])
const total = ref(0)
const page = ref(1)
const size = ref(10)
const keyword = ref('')
const loading = ref(false)
const showCreate = ref(false)
const saving = ref(false)
const createForm = ref({ name: '', description: '', embeddingModelId: '' })
const embeddingModels = ref<ModelConfig[]>([])

async function load() {
  loading.value = true
  try {
    const res = await knowledgeApi.listBases({
      page: page.value,
      size: size.value,
      keyword: keyword.value || undefined,
    })
    list.value = res.list
    total.value = res.total
  } catch (err) {
    console.warn('[knowledge-list] load failed', err)
  } finally {
    loading.value = false
  }
}

async function loadEmbeddingModels() {
  try {
    const res = await modelApi.list({ page: 1, size: 100, modelType: 'embedding' })
    embeddingModels.value = res.list
    if (embeddingModels.value.length && !createForm.value.embeddingModelId) {
      createForm.value.embeddingModelId = embeddingModels.value[0].id
    }
  } catch (err) {
    console.warn('[knowledge-list] load embedding models failed', err)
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
function gotoDetail(kb: KnowledgeBase) {
  router.push(`/knowledge/${kb.id}`)
}
async function onDelete(kb: KnowledgeBase) {
  await ElMessageBox.confirm(`确定要删除知识库「${kb.name}」吗?该操作不可恢复。`, '提示', { type: 'warning' })
  await knowledgeApi.removeBase(kb.id)
  ElMessage.success('已删除')
  load()
}
function openCreate() {
  createForm.value = { name: '', description: '', embeddingModelId: embeddingModels.value[0]?.id || '' }
  showCreate.value = true
}
async function onCreate() {
  if (!createForm.value.name) {
    ElMessage.warning('请输入知识库名称')
    return
  }
  if (!createForm.value.embeddingModelId) {
    ElMessage.warning('请选择 embedding 模型')
    return
  }
  saving.value = true
  try {
    await knowledgeApi.createBase(createForm.value)
    ElMessage.success('已创建')
    showCreate.value = false
    load()
  } finally {
    saving.value = false
  }
}

function statusType(s: KnowledgeStatus): 'success' | 'warning' | 'danger' {
  return ({ building: 'warning', ready: 'success', failed: 'danger' } as const)[s]
}
function statusLabel(s: KnowledgeStatus) {
  return { building: '构建中', ready: '就绪', failed: '失败' }[s] || s
}

onMounted(() => {
  load()
  loadEmbeddingModels()
})
</script>

<template>
  <div class="page-container">
    <ElCard shadow="never">
      <div class="page-header">
        <h2 class="page-title">知识库管理</h2>
        <ElButton type="primary" :icon="Plus" @click="openCreate">新建知识库</ElButton>
      </div>

      <div class="filter-bar">
        <ElInput v-model="keyword" placeholder="搜索知识库" :prefix-icon="Search" clearable
          class="filter-search" @keyup.enter="onSearch" />
        <ElButton type="primary" plain @click="onSearch">查询</ElButton>
      </div>

      <ElTable v-loading="loading" :data="list" stripe>
        <ElTableColumn label="名称" min-width="200">
          <template #default="{ row }">
            <div class="name-cell">
              <ElIcon class="name-icon"><Folder /></ElIcon>
              <span>{{ (row as KnowledgeBase).name }}</span>
            </div>
          </template>
        </ElTableColumn>
        <ElTableColumn prop="description" label="描述" min-width="200" show-overflow-tooltip />
        <ElTableColumn label="状态" width="100">
          <template #default="{ row }">
            <ElTag :type="statusType((row as KnowledgeBase).status)" size="small">
              {{ statusLabel((row as KnowledgeBase).status) }}
            </ElTag>
          </template>
        </ElTableColumn>
        <ElTableColumn prop="documentCount" label="文档" width="100" align="right" />
        <ElTableColumn prop="chunkCount" label="分块" width="100" align="right" />
        <ElTableColumn label="大小" width="120" align="right">
          <template #default="{ row }">{{ (((row as KnowledgeBase).totalSize || 0) / 1024 / 1024).toFixed(2) }} MB</template>
        </ElTableColumn>
        <ElTableColumn prop="updatedAt" label="更新时间" width="180" />
        <ElTableColumn label="操作" width="160" fixed="right">
          <template #default="{ row }">
            <ElButton link type="primary" :icon="View" @click="gotoDetail(row as KnowledgeBase)">查看</ElButton>
            <ElButton link type="danger" :icon="Delete" @click="onDelete(row as KnowledgeBase)" />
          </template>
        </ElTableColumn>
        <template #empty>
          <ElEmpty description="暂无知识库" />
        </template>
      </ElTable>

      <div class="pagination-wrap">
        <ElPagination v-model:current-page="page" :page-size="size" :total="total"
          layout="total, prev, pager, next, jumper" @current-change="onPageChange" />
      </div>
    </ElCard>

    <ElDialog v-model="showCreate" title="新建知识库" width="500px">
      <ElForm :model="createForm" label-width="100px">
        <ElFormItem label="名称" required>
          <ElInput v-model="createForm.name" placeholder="为知识库起个名字" maxlength="60" show-word-limit />
        </ElFormItem>
        <ElFormItem label="描述">
          <ElInput v-model="createForm.description" type="textarea" :rows="2" placeholder="描述知识库的内容范围" />
        </ElFormItem>
        <ElFormItem label="Embedding 模型" required>
          <ElSelect v-model="createForm.embeddingModelId" placeholder="选择 Embedding 模型" style="width: 100%">
            <ElOption v-for="m in embeddingModels" :key="m.id"
              :label="`${m.displayName} (${m.name})`" :value="m.id" />
          </ElSelect>
        </ElFormItem>
      </ElForm>
      <template #footer>
        <ElButton @click="showCreate = false">取消</ElButton>
        <ElButton type="primary" :loading="saving" @click="onCreate">创建</ElButton>
      </template>
    </ElDialog>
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
.name-cell {
  display: flex;
  align-items: center;
  gap: 6px;
}
.name-icon {
  color: $primary-color;
}
</style>
