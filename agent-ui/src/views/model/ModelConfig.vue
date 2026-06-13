<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import {
  ElCard,
  ElButton,
  ElTable,
  ElTableColumn,
  ElTag,
  ElPagination,
  ElEmpty,
  ElDialog,
  ElForm,
  ElFormItem,
  ElInput,
  ElInputNumber,
  ElSelect,
  ElOption,
  ElSwitch,
} from 'element-plus'
import { Plus, Edit, Delete, Connection } from '@element-plus/icons-vue'
import { modelApi, type ModelConfig, type ModelConfigCreatePayload, type ModelProvider } from '@/api/model'

const list = ref<ModelConfig[]>([])
const total = ref(0)
const page = ref(1)
const size = ref(10)
const loading = ref(false)
const providerFilter = ref<ModelProvider | ''>('')
const showEdit = ref(false)
const saving = ref(false)
const editing = ref<ModelConfig | null>(null)

const form = reactive<ModelConfigCreatePayload>({
  name: '',
  displayName: '',
  provider: 'openai',
  endpoint: '',
  apiKey: '',
  modelType: 'chat',
  maxContextTokens: 8192,
  description: '',
  enabled: true,
})

const providerOptions: { value: ModelProvider; label: string }[] = [
  { value: 'openai', label: 'OpenAI' },
  { value: 'anthropic', label: 'Anthropic' },
  { value: 'gemini', label: 'Gemini' },
  { value: 'qwen', label: '通义千问' },
  { value: 'deepseek', label: 'DeepSeek' },
  { value: 'ollama', label: 'Ollama' },
  { value: 'custom', label: '自定义' },
]

async function load() {
  loading.value = true
  try {
    const res = await modelApi.list({
      page: page.value,
      size: size.value,
      provider: (providerFilter.value || undefined) as ModelProvider | undefined,
    })
    list.value = res.list
    total.value = res.total
  } catch (err) {
    console.warn('[model-config] load failed', err)
  } finally {
    loading.value = false
  }
}

function onPageChange(p: number) {
  page.value = p
  load()
}
function openCreate() {
  editing.value = null
  Object.assign(form, {
    name: '', displayName: '', provider: 'openai', endpoint: '', apiKey: '',
    modelType: 'chat', maxContextTokens: 8192, description: '', enabled: true,
  })
  showEdit.value = true
}
function openEdit(m: ModelConfig) {
  editing.value = m
  Object.assign(form, {
    name: m.name, displayName: m.displayName, provider: m.provider,
    endpoint: m.endpoint || '', apiKey: '', modelType: m.modelType,
    maxContextTokens: m.maxContextTokens, description: m.description || '', enabled: m.enabled,
  })
  showEdit.value = true
}
async function onSave() {
  if (!form.name || !form.displayName) {
    ElMessage.warning('请填写完整')
    return
  }
  saving.value = true
  try {
    if (editing.value) {
      const payload = { ...form }
      if (!payload.apiKey) delete (payload as Partial<ModelConfigCreatePayload>).apiKey
      await modelApi.update(editing.value.id, payload)
      ElMessage.success('已更新')
    } else {
      await modelApi.create(form)
      ElMessage.success('已创建')
    }
    showEdit.value = false
    load()
  } finally {
    saving.value = false
  }
}
async function onDelete(m: ModelConfig) {
  await ElMessageBox.confirm(`确定要删除模型「${m.displayName}」吗?`, '提示', { type: 'warning' })
  await modelApi.remove(m.id)
  ElMessage.success('已删除')
  load()
}
async function onTest(m: ModelConfig) {
  const loadingMsg = ElMessage({ message: '正在测试连接…', duration: 0 })
  try {
    const res = await modelApi.testConnection(m.id)
    loadingMsg.close()
    if (res.ok) ElMessage.success(`连接成功,延迟 ${res.latencyMs}ms`)
    else ElMessage.error(res.message || '连接失败')
  } catch (err) {
    loadingMsg.close()
    console.error('[model-config] test failed', err)
  }
}

onMounted(load)
</script>

<template>
  <div class="page-container">
    <ElCard shadow="never">
      <div class="page-header">
        <h2 class="page-title">模型配置</h2>
        <ElButton type="primary" :icon="Plus" @click="openCreate">添加模型</ElButton>
      </div>

      <div class="filter-bar">
        <ElSelect v-model="providerFilter" placeholder="选择供应商" clearable class="filter-provider" @change="load">
          <ElOption v-for="p in providerOptions" :key="p.value" :label="p.label" :value="p.value" />
        </ElSelect>
      </div>

      <ElTable v-loading="loading" :data="list" stripe>
        <ElTableColumn prop="displayName" label="显示名称" min-width="160" />
        <ElTableColumn prop="name" label="模型 ID" min-width="180" />
        <ElTableColumn label="供应商" width="120">
          <template #default="{ row }">
            <ElTag size="small">{{ (row as ModelConfig).provider }}</ElTag>
          </template>
        </ElTableColumn>
        <ElTableColumn label="类型" width="100">
          <template #default="{ row }">
            <ElTag :type="(row as ModelConfig).modelType === 'chat' ? 'primary' : 'success'" size="small">
              {{ (row as ModelConfig).modelType }}
            </ElTag>
          </template>
        </ElTableColumn>
        <ElTableColumn prop="maxContextTokens" label="上下文" width="100" align="right" />
        <ElTableColumn label="状态" width="80">
          <template #default="{ row }">
            <ElTag :type="(row as ModelConfig).enabled ? 'success' : 'info'" size="small">
              {{ (row as ModelConfig).enabled ? '启用' : '禁用' }}
            </ElTag>
          </template>
        </ElTableColumn>
        <ElTableColumn prop="updatedAt" label="更新时间" width="180" />
        <ElTableColumn label="操作" width="220" fixed="right">
          <template #default="{ row }">
            <ElButton link type="primary" :icon="Connection" @click="onTest(row as ModelConfig)">测试</ElButton>
            <ElButton link type="primary" :icon="Edit" @click="openEdit(row as ModelConfig)" />
            <ElButton link type="danger" :icon="Delete" @click="onDelete(row as ModelConfig)" />
          </template>
        </ElTableColumn>
        <template #empty>
          <ElEmpty description="暂无模型配置" />
        </template>
      </ElTable>

      <div class="pagination-wrap">
        <ElPagination v-model:current-page="page" :page-size="size" :total="total"
          layout="total, prev, pager, next, jumper" @current-change="onPageChange" />
      </div>
    </ElCard>

    <ElDialog v-model="showEdit" :title="editing ? '编辑模型' : '添加模型'" width="560px" destroy-on-close>
      <ElForm :model="form" label-width="100px">
        <ElFormItem label="显示名称" required>
          <ElInput v-model="form.displayName" placeholder="例如:GPT-4 Turbo" />
        </ElFormItem>
        <ElFormItem label="模型 ID" required>
          <ElInput v-model="form.name" placeholder="例如:gpt-4-turbo" />
        </ElFormItem>
        <ElFormItem label="供应商" required>
          <ElSelect v-model="form.provider" style="width: 100%">
            <ElOption v-for="p in providerOptions" :key="p.value" :label="p.label" :value="p.value" />
          </ElSelect>
        </ElFormItem>
        <ElFormItem label="类型" required>
          <ElSelect v-model="form.modelType" style="width: 100%">
            <ElOption label="Chat" value="chat" />
            <ElOption label="Embedding" value="embedding" />
            <ElOption label="Rerank" value="rerank" />
          </ElSelect>
        </ElFormItem>
        <ElFormItem label="Endpoint">
          <ElInput v-model="form.endpoint" placeholder="自定义 API 端点(可选)" />
        </ElFormItem>
        <ElFormItem label="API Key">
          <ElInput v-model="form.apiKey" type="password" show-password
            :placeholder="editing ? '留空表示不修改' : '请输入 API Key'" />
        </ElFormItem>
        <ElFormItem label="上下文长度">
          <ElInputNumber v-model="form.maxContextTokens" :min="512" :max="2000000" :step="512" />
        </ElFormItem>
        <ElFormItem label="描述">
          <ElInput v-model="form.description" type="textarea" :rows="2" />
        </ElFormItem>
        <ElFormItem label="启用">
          <ElSwitch v-model="form.enabled" />
        </ElFormItem>
      </ElForm>
      <template #footer>
        <ElButton @click="showEdit = false">取消</ElButton>
        <ElButton type="primary" :loading="saving" @click="onSave">保存</ElButton>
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
  margin-bottom: 16px;
  .filter-provider {
    width: 200px;
  }
}
.pagination-wrap {
  display: flex;
  justify-content: flex-end;
  margin-top: 16px;
}
</style>
