<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import {
  ElCard,
  ElButton,
  ElTable,
  ElTableColumn,
  ElEmpty,
  ElDialog,
  ElForm,
  ElFormItem,
  ElInput,
  ElTree,
} from 'element-plus'
import { Plus, Edit, Delete } from '@element-plus/icons-vue'
import { request } from '@/api/request'

interface Role {
  id: string
  code: string
  name: string
  description?: string
  permissions: string[]
  userCount: number
  createdAt: string
}

const list = ref<Role[]>([])
const loading = ref(false)
const showEdit = ref(false)
const saving = ref(false)
const editing = ref<Role | null>(null)
const form = ref({ code: '', name: '', description: '', permissions: [] as string[] })
const treeRef = ref()
const defaultCheckedKeys = ref<string[]>([])

const permissionTree = [
  { id: 'agent', label: '智能体', children: [
    { id: 'agent:read', label: '查看' },
    { id: 'agent:write', label: '编辑' },
    { id: 'agent:delete', label: '删除' },
    { id: 'agent:publish', label: '发布' },
  ]},
  { id: 'workflow', label: '工作流', children: [
    { id: 'workflow:read', label: '查看' },
    { id: 'workflow:write', label: '编辑' },
    { id: 'workflow:run', label: '执行' },
    { id: 'workflow:publish', label: '发布' },
  ]},
  { id: 'knowledge', label: '知识库', children: [
    { id: 'knowledge:read', label: '查看' },
    { id: 'knowledge:write', label: '编辑' },
    { id: 'knowledge:upload', label: '上传' },
  ]},
  { id: 'conversation', label: '对话', children: [
    { id: 'conversation:read', label: '查看' },
    { id: 'conversation:delete', label: '删除' },
  ]},
  { id: 'model', label: '模型', children: [
    { id: 'model:read', label: '查看' },
    { id: 'model:write', label: '配置' },
  ]},
  { id: 'system', label: '系统', children: [
    { id: 'system:user', label: '用户管理' },
    { id: 'system:role', label: '角色管理' },
  ]},
]

const demoRoles: Role[] = [
  { id: 'r-1', code: 'admin', name: '系统管理员', description: '拥有系统全部权限', permissions: ['*'], userCount: 2, createdAt: '2024-01-15 09:00:00' },
  { id: 'r-2', code: 'developer', name: '开发者', description: '负责智能体和工作流的开发',
    permissions: ['agent:read', 'agent:write', 'agent:publish', 'workflow:read', 'workflow:write', 'workflow:run', 'workflow:publish', 'knowledge:read', 'knowledge:write', 'model:read'],
    userCount: 8, createdAt: '2024-02-01 10:00:00' },
  { id: 'r-3', code: 'operator', name: '运营', description: '管理知识库和查看对话',
    permissions: ['conversation:read', 'knowledge:read', 'knowledge:write', 'knowledge:upload', 'agent:read'],
    userCount: 5, createdAt: '2024-03-10 14:00:00' },
  { id: 'r-4', code: 'viewer', name: '只读访客', description: '仅可查看',
    permissions: ['agent:read', 'workflow:read', 'knowledge:read', 'model:read'],
    userCount: 12, createdAt: '2024-04-05 16:00:00' },
]

async function load() {
  loading.value = true
  try {
    const res = await request<{ list: Role[]; total: number }>({ url: '/system/roles', method: 'GET' })
    list.value = res.list
  } catch (err) {
    list.value = demoRoles
  } finally {
    loading.value = false
  }
}
function openCreate() {
  editing.value = null
  form.value = { code: '', name: '', description: '', permissions: [] }
  defaultCheckedKeys.value = []
  showEdit.value = true
}
function openEdit(role: Role) {
  editing.value = role
  form.value = { code: role.code, name: role.name, description: role.description || '', permissions: [...role.permissions] }
  defaultCheckedKeys.value = role.permissions.filter((p) => p !== '*')
  showEdit.value = true
}
async function onSave() {
  if (!form.value.code || !form.value.name) {
    ElMessage.warning('请填写角色编码和名称')
    return
  }
  const checked = treeRef.value?.getCheckedKeys() || []
  const halfChecked = treeRef.value?.getHalfCheckedKeys() || []
  form.value.permissions = [...checked, ...halfChecked]
  saving.value = true
  try {
    ElMessage.success(editing.value ? '已保存(本地演示)' : '已创建(本地演示)')
    showEdit.value = false
    load()
  } finally {
    saving.value = false
  }
}
async function onDelete(role: Role) {
  await ElMessageBox.confirm(`确定要删除角色「${role.name}」吗?`, '提示', { type: 'warning' })
  ElMessage.success('已删除(本地演示)')
  load()
}
onMounted(load)
</script>

<template>
  <div class="page-container">
    <ElCard shadow="never">
      <div class="page-header">
        <h2 class="page-title">角色管理</h2>
        <ElButton type="primary" :icon="Plus" @click="openCreate">新建角色</ElButton>
      </div>

      <ElTable v-loading="loading" :data="list" stripe>
        <ElTableColumn prop="code" label="角色编码" width="140" />
        <ElTableColumn prop="name" label="角色名称" min-width="140" />
        <ElTableColumn prop="description" label="描述" min-width="240" show-overflow-tooltip />
        <ElTableColumn label="权限数" width="100" align="right">
          <template #default="{ row }">{{ (row as Role).permissions.length }}</template>
        </ElTableColumn>
        <ElTableColumn prop="userCount" label="用户数" width="100" align="right" />
        <ElTableColumn prop="createdAt" label="创建时间" width="180" />
        <ElTableColumn label="操作" width="160" fixed="right">
          <template #default="{ row }">
            <ElButton link type="primary" :icon="Edit" @click="openEdit(row as Role)" />
            <ElButton link type="danger" :icon="Delete" @click="onDelete(row as Role)" />
          </template>
        </ElTableColumn>
        <template #empty>
          <ElEmpty description="暂无角色" />
        </template>
      </ElTable>
    </ElCard>

    <ElDialog v-model="showEdit" :title="editing ? '编辑角色' : '新建角色'" width="560px" destroy-on-close>
      <ElForm :model="form" label-width="100px">
        <ElFormItem label="角色编码" required>
          <ElInput v-model="form.code" :disabled="!!editing" placeholder="例如:developer" />
        </ElFormItem>
        <ElFormItem label="角色名称" required>
          <ElInput v-model="form.name" placeholder="例如:开发者" />
        </ElFormItem>
        <ElFormItem label="描述">
          <ElInput v-model="form.description" type="textarea" :rows="2" />
        </ElFormItem>
        <ElFormItem label="权限">
          <div class="permission-tree-wrap">
            <ElTree ref="treeRef" :data="permissionTree" show-checkbox node-key="id"
              :default-checked-keys="defaultCheckedKeys" :default-expand-all="true" />
          </div>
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
.permission-tree-wrap {
  max-height: 320px;
  overflow: auto;
  border: 1px solid $border-color;
  border-radius: 4px;
  padding: 8px;
  width: 100%;
}
</style>
