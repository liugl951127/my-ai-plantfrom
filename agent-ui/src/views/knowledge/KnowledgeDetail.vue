<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import {
  ElCard,
  ElButton,
  ElTable,
  ElTableColumn,
  ElTag,
  ElEmpty,
  ElPagination,
  ElDescriptions,
  ElDescriptionsItem,
  ElSkeleton,
} from 'element-plus'
import { ArrowLeft, Delete, Refresh } from '@element-plus/icons-vue'
import KnowledgeUploader from '@/components/KnowledgeUploader.vue'
import { knowledgeApi, type KnowledgeBase, type KnowledgeDocument } from '@/api/knowledge'

const route = useRoute()
const router = useRouter()
const id = ref<string>(route.params.id as string)
const loading = ref(false)
const detail = ref<KnowledgeBase | null>(null)
const documents = ref<KnowledgeDocument[]>([])
const total = ref(0)
const page = ref(1)
const size = ref(20)
const uploading = ref(false)

async function loadDetail() {
  try {
    const list = await knowledgeApi.listBases({ page: 1, size: 100 })
    detail.value = list.list.find((k) => k.id === id.value) || null
  } catch (err) {
    console.error('[knowledge-detail] load base failed', err)
  }
}

async function loadDocuments() {
  loading.value = true
  try {
    const res = await knowledgeApi.listDocuments(id.value, { page: page.value, size: size.value })
    documents.value = res.list
    total.value = res.total
  } catch (err) {
    console.warn('[knowledge-detail] load documents failed', err)
  } finally {
    loading.value = false
  }
}

async function onUpload(file: File) {
  uploading.value = true
  try {
    await knowledgeApi.uploadDocument(id.value, file)
    ElMessage.success(`已上传: ${file.name}`)
    loadDocuments()
    loadDetail()
  } catch (err) {
    console.error('[knowledge-detail] upload failed', err)
    ElMessage.error('上传失败')
  } finally {
    uploading.value = false
  }
}

async function onDelete(doc: KnowledgeDocument) {
  await ElMessageBox.confirm(`确定要删除文档「${doc.name}」吗?`, '提示', { type: 'warning' })
  await knowledgeApi.removeDocument(id.value, doc.id)
  ElMessage.success('已删除')
  loadDocuments()
  loadDetail()
}

function statusType(s: KnowledgeDocument['status']): 'primary' | 'success' | 'warning' | 'info' | 'danger' {
  return ({
    pending: 'info',
    parsing: 'warning',
    chunked: 'primary',
    embedded: 'success',
    failed: 'danger',
  } as const)[s]
}
function statusLabel(s: KnowledgeDocument['status']) {
  return {
    pending: '等待处理', parsing: '解析中', chunked: '已分块',
    embedded: '已嵌入', failed: '失败',
  }[s]
}
function formatSize(bytes: number) {
  if (bytes < 1024) return `${bytes} B`
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`
  if (bytes < 1024 * 1024 * 1024) return `${(bytes / 1024 / 1024).toFixed(2)} MB`
  return `${(bytes / 1024 / 1024 / 1024).toFixed(2)} GB`
}
function goBack() {
  router.push('/knowledge')
}

onMounted(() => {
  loadDetail()
  loadDocuments()
})
</script>

<template>
  <div class="page-container">
    <div class="page-header">
      <ElButton :icon="ArrowLeft" text @click="goBack">返回列表</ElButton>
      <h2 class="page-title">{{ detail?.name || '知识库详情' }}</h2>
      <ElButton :icon="Refresh" @click="loadDocuments">刷新</ElButton>
    </div>

    <ElCard shadow="never" class="info-card">
      <ElSkeleton v-if="!detail" :rows="3" animated />
      <ElDescriptions v-else :column="3" border>
        <ElDescriptionsItem label="名称">{{ detail.name }}</ElDescriptionsItem>
        <ElDescriptionsItem label="状态">
          <ElTag :type="detail.status === 'ready' ? 'success' : 'warning'" size="small">
            {{ detail.status }}
          </ElTag>
        </ElDescriptionsItem>
        <ElDescriptionsItem label="Embedding 模型">{{ detail.embeddingModelId }}</ElDescriptionsItem>
        <ElDescriptionsItem label="描述" :span="3">{{ detail.description || '-' }}</ElDescriptionsItem>
        <ElDescriptionsItem label="文档数">{{ detail.documentCount }}</ElDescriptionsItem>
        <ElDescriptionsItem label="分块数">{{ detail.chunkCount }}</ElDescriptionsItem>
        <ElDescriptionsItem label="总大小">{{ formatSize(detail.totalSize) }}</ElDescriptionsItem>
      </ElDescriptions>
    </ElCard>

    <ElCard shadow="never" class="docs-card">
      <template #header>
        <div class="card-title">文档列表</div>
      </template>
      <KnowledgeUploader class="uploader" :loading="uploading" @upload="onUpload" />
      <ElTable v-loading="loading" :data="documents" stripe>
        <ElTableColumn prop="name" label="文件名" min-width="240" show-overflow-tooltip />
        <ElTableColumn label="大小" width="120" align="right">
          <template #default="{ row }">{{ formatSize((row as KnowledgeDocument).size) }}</template>
        </ElTableColumn>
        <ElTableColumn prop="mimeType" label="类型" width="140" />
        <ElTableColumn label="状态" width="100">
          <template #default="{ row }">
            <ElTag :type="statusType((row as KnowledgeDocument).status)" size="small">
              {{ statusLabel((row as KnowledgeDocument).status) }}
            </ElTag>
          </template>
        </ElTableColumn>
        <ElTableColumn prop="chunkCount" label="分块" width="80" align="right" />
        <ElTableColumn prop="createdAt" label="上传时间" width="180" />
        <ElTableColumn label="操作" width="100" fixed="right">
          <template #default="{ row }">
            <ElButton link type="danger" :icon="Delete" @click="onDelete(row as KnowledgeDocument)" />
          </template>
        </ElTableColumn>
        <template #empty>
          <ElEmpty description="暂无文档,使用上方上传区域添加" />
        </template>
      </ElTable>
      <div class="pagination-wrap">
        <ElPagination v-model:current-page="page" :page-size="size" :total="total"
          layout="total, prev, pager, next, jumper" @current-change="loadDocuments" />
      </div>
    </ElCard>
  </div>
</template>

<style scoped lang="scss">
.page-header {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 16px;
}
.page-title {
  font-size: 18px;
  font-weight: 600;
  margin: 0;
  flex: 1;
}
.info-card,
.docs-card {
  margin-bottom: 16px;
}
.uploader {
  margin-bottom: 12px;
}
.pagination-wrap {
  display: flex;
  justify-content: flex-end;
  margin-top: 12px;
}
</style>
