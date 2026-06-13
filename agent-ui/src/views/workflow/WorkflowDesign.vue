<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { ElCard, ElButton, ElInput, ElTag } from 'element-plus'
import { ArrowLeft, Document, VideoPlay, Check } from '@element-plus/icons-vue'
import WorkflowEditor from '@/components/WorkflowEditor.vue'
import { workflowApi, type Workflow } from '@/api/workflow'

const route = useRoute()
const router = useRouter()
const id = ref<string | null>((route.params.id as string) || null)

const name = ref('未命名工作流')
const description = ref('')
const saving = ref(false)
const status = ref<string>('')
const editorRef = ref<InstanceType<typeof WorkflowEditor> | null>(null)

async function loadWorkflow() {
  if (!id.value) return
  try {
    const wf = await workflowApi.detail(id.value)
    name.value = wf.name
    description.value = wf.description || ''
    status.value = wf.status
    editorRef.value?.setData(wf.nodes || [], wf.edges || [])
  } catch (err) {
    console.error('[workflow-design] load failed', err)
  }
}

async function onSave() {
  if (!editorRef.value) return
  const data = editorRef.value.getData()
  saving.value = true
  try {
    if (id.value) {
      await workflowApi.update(id.value, {
        name: name.value,
        description: description.value,
        nodes: data.nodes,
        edges: data.edges,
      })
      ElMessage.success('已保存')
    } else {
      const created = await workflowApi.create({
        name: name.value,
        description: description.value,
        nodes: data.nodes,
        edges: data.edges,
      })
      ElMessage.success('已创建')
      router.replace(`/workflows/${created.id}`)
    }
  } finally {
    saving.value = false
  }
}

async function onPublish() {
  if (!id.value) {
    ElMessage.warning('请先保存工作流')
    return
  }
  try {
    const wf = await workflowApi.publish(id.value)
    status.value = wf.status
    ElMessage.success('已发布')
  } catch (err) {
    console.error('[workflow-design] publish failed', err)
  }
}

async function onRun() {
  if (!id.value) {
    ElMessage.warning('请先保存工作流')
    return
  }
  try {
    const res = await workflowApi.run(id.value, { input: 'test' })
    ElMessage.success(`已启动运行,ID: ${res.runId}`)
  } catch (err) {
    console.error('[workflow-design] run failed', err)
  }
}

function goBack() {
  router.push('/workflows')
}

onMounted(loadWorkflow)
</script>

<template>
  <div class="page-container workflow-design">
    <div class="page-header">
      <ElButton :icon="ArrowLeft" text @click="goBack">返回列表</ElButton>
      <ElInput v-model="name" placeholder="工作流名称" class="name-input" />
      <div class="header-actions">
        <ElTag v-if="status" :type="status === 'published' ? 'success' : 'info'">
          {{ status === 'published' ? '已发布' : status === 'archived' ? '已归档' : '草稿' }}
        </ElTag>
        <ElButton :icon="Document" @click="onSave" :loading="saving">保存</ElButton>
        <ElButton :icon="Check" type="primary" @click="onPublish">发布</ElButton>
        <ElButton :icon="VideoPlay" type="success" @click="onRun">运行</ElButton>
      </div>
    </div>

    <ElCard shadow="never" class="editor-card">
      <template #header>
        <ElInput v-model="description" placeholder="工作流描述(可选)" size="small" class="desc-input" />
      </template>
      <WorkflowEditor ref="editorRef" class="editor-host" />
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
.name-input {
  flex: 1;
  max-width: 360px;
}
.header-actions {
  display: flex;
  gap: 8px;
}
.desc-input {
  max-width: 480px;
}
.editor-card {
  :deep(.el-card__body) {
    padding: 0;
  }
}
.editor-host {
  height: calc(100vh - 240px);
  min-height: 480px;
}
</style>
