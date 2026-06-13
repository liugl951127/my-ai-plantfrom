<script setup lang="ts">
import { onMounted, ref, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import {
  ElCard,
  ElForm,
  ElFormItem,
  ElInput,
  ElButton,
  ElSelect,
  ElOption,
  ElTag,
  ElDivider,
} from 'element-plus'
import { Check, Close, ArrowLeft } from '@element-plus/icons-vue'
import { useAgentStore } from '@/stores/agent'
import { modelApi, type ModelConfig } from '@/api/model'
import { knowledgeApi, type KnowledgeBase } from '@/api/knowledge'

const route = useRoute()
const router = useRouter()
const store = useAgentStore()

const id = ref<string | null>((route.params.id as string) || null)
const formRef = ref()
const saving = ref(false)

const form = ref({
  name: '',
  description: '',
  systemPrompt: '',
  modelId: '',
  tools: [] as string[],
  knowledgeBaseIds: [] as string[],
})

const models = ref<ModelConfig[]>([])
const knowledgeBases = ref<KnowledgeBase[]>([])

const availableTools = [
  { id: 'web_search', label: 'Web 搜索' },
  { id: 'code_interpreter', label: '代码执行' },
  { id: 'calculator', label: '计算器' },
  { id: 'http_fetch', label: 'HTTP 请求' },
  { id: 'datetime', label: '日期时间' },
]

const rules = {
  name: [{ required: true, message: '请输入智能体名称', trigger: 'blur' }],
  systemPrompt: [{ required: true, message: '请输入系统提示词', trigger: 'blur' }],
  modelId: [{ required: true, message: '请选择模型', trigger: 'change' }],
}

async function loadModels() {
  try {
    const res = await modelApi.list({ page: 1, size: 100 })
    models.value = res.list.filter((m) => m.modelType === 'chat')
  } catch (err) {
    console.warn('[agent-editor] load models failed', err)
  }
}

async function loadKnowledge() {
  try {
    const res = await knowledgeApi.listBases({ page: 1, size: 100 })
    knowledgeBases.value = res.list.filter((k) => k.status === 'ready')
  } catch (err) {
    console.warn('[agent-editor] load knowledge failed', err)
  }
}

async function loadAgent() {
  if (!id.value) return
  try {
    const agent = await store.fetchDetail(id.value)
    form.value = {
      name: agent.name,
      description: agent.description || '',
      systemPrompt: agent.systemPrompt,
      modelId: agent.modelId,
      tools: [...(agent.tools || [])],
      knowledgeBaseIds: [...(agent.knowledgeBaseIds || [])],
    }
  } catch (err) {
    console.error('[agent-editor] load agent failed', err)
  }
}

async function onSave() {
  if (!formRef.value) return
  const valid = await formRef.value.validate().catch(() => false)
  if (!valid) return
  saving.value = true
  try {
    if (id.value) {
      await store.update(id.value, form.value)
      ElMessage.success('已保存')
    } else {
      const created = await store.create(form.value)
      ElMessage.success('已创建')
      router.replace(`/agents/${created.id}/edit`)
    }
  } finally {
    saving.value = false
  }
}

function onCancel() {
  router.push('/agents')
}

watch(
  () => route.params.id,
  (v) => {
    id.value = (v as string) || null
    if (id.value) loadAgent()
  },
)

onMounted(() => {
  loadModels()
  loadKnowledge()
  loadAgent()
})
</script>

<template>
  <div class="page-container">
    <div class="page-header">
      <ElButton :icon="ArrowLeft" text @click="onCancel">返回列表</ElButton>
      <h2 class="page-title">{{ id ? '编辑智能体' : '新建智能体' }}</h2>
      <div class="header-actions">
        <ElButton :icon="Close" @click="onCancel">取消</ElButton>
        <ElButton type="primary" :icon="Check" :loading="saving" @click="onSave">保存</ElButton>
      </div>
    </div>

    <ElCard shadow="never">
      <ElForm ref="formRef" :model="form" :rules="rules" label-width="100px" label-position="right">
        <ElFormItem label="名称" prop="name">
          <ElInput v-model="form.name" placeholder="为您的智能体起个名字" maxlength="60" show-word-limit />
        </ElFormItem>
        <ElFormItem label="描述">
          <ElInput v-model="form.description" type="textarea" :rows="2"
            placeholder="一句话描述智能体的功能" />
        </ElFormItem>
        <ElFormItem label="模型" prop="modelId">
          <ElSelect v-model="form.modelId" placeholder="选择底层模型" style="width: 100%">
            <ElOption v-for="m in models" :key="m.id" :label="`${m.displayName} (${m.name})`" :value="m.id" />
          </ElSelect>
        </ElFormItem>

        <ElDivider content-position="left">系统提示词</ElDivider>
        <ElFormItem label="Prompt" prop="systemPrompt">
          <ElInput v-model="form.systemPrompt" type="textarea" :rows="8"
            placeholder="描述智能体的角色、能力、行为规范等" />
        </ElFormItem>

        <ElDivider content-position="left">能力配置</ElDivider>
        <ElFormItem label="可用工具">
          <ElSelect v-model="form.tools" multiple placeholder="选择智能体可调用的工具" style="width: 100%">
            <ElOption v-for="t in availableTools" :key="t.id" :label="t.label" :value="t.id" />
          </ElSelect>
        </ElFormItem>
        <ElFormItem label="关联知识库">
          <ElSelect v-model="form.knowledgeBaseIds" multiple placeholder="为智能体提供知识检索" style="width: 100%">
            <ElOption v-for="k in knowledgeBases" :key="k.id"
              :label="`${k.name} (${k.documentCount} 文档)`" :value="k.id" />
          </ElSelect>
        </ElFormItem>

        <ElFormItem v-if="form.tools.length" label="已选工具">
          <ElTag v-for="t in form.tools" :key="t" type="success" class="tag-item" closable>
            {{ availableTools.find((x) => x.id === t)?.label || t }}
          </ElTag>
        </ElFormItem>
      </ElForm>
    </ElCard>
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
.header-actions {
  display: flex;
  gap: 8px;
}
.tag-item {
  margin-right: 6px;
}
</style>
