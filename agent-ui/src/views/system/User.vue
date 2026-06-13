<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import {
  ElCard,
  ElButton,
  ElTable,
  ElTableColumn,
  ElTag,
  ElEmpty,
  ElPagination,
  ElInput,
  ElDialog,
  ElForm,
  ElFormItem,
  ElSelect,
  ElOption,
  ElSwitch,
} from 'element-plus'
import { Plus, Edit, Delete, Search } from '@element-plus/icons-vue'
import { authApi, type UserInfo } from '@/api/auth'
import { request } from '@/api/request'

interface UserRow extends UserInfo {
  enabled?: boolean
  createdAt?: string
}

const list = ref<UserRow[]>([])
const total = ref(0)
const page = ref(1)
const size = ref(10)
const loading = ref(false)
const keyword = ref('')
const showEdit = ref(false)
const saving = ref(false)
const editing = ref<UserRow | null>(null)

const form = ref({ username: '', nickname: '', email: '', roles: [] as string[], enabled: true })

const allRoles = [
  { value: 'admin', label: '管理员' },
  { value: 'developer', label: '开发者' },
  { value: 'operator', label: '运营' },
  { value: 'viewer', label: '访客' },
]

const demoUsers: UserRow[] = [
  { id: 'u-1', username: 'admin', nickname: '系统管理员', email: 'admin@agent.local', roles: ['admin'], permissions: ['*'], enabled: true, createdAt: '2024-01-15 09:00:00' },
  { id: 'u-2', username: 'dev01', nickname: '开发者小张', email: 'dev01@agent.local', roles: ['developer'], permissions: ['agent:read', 'agent:write', 'workflow:read'], enabled: true, createdAt: '2024-03-22 14:20:00' },
  { id: 'u-3', username: 'ops01', nickname: '运营小李', email: 'ops01@agent.local', roles: ['operator'], permissions: ['conversation:read', 'knowledge:read'], enabled: false, createdAt: '2024-05-10 11:00:00' },
]

async function load() {
  loading.value = true
  try {
    const res = await request<{ list: UserRow[]; total: number }>({
      url: '/system/users', method: 'GET',
      params: { page: page.value, size: size.value, keyword: keyword.value || undefined },
    })
    list.value = res.list
    total.value = res.total
  } catch (err) {
    list.value = demoUsers
    total.value = demoUsers.length
  } finally {
    loading.value = false
  }
}

function onSearch() { page.value = 1; load() }
function onPageChange(p: number) { page.value = p; load() }
function openCreate() {
  editing.value = null
  form.value = { username: '', nickname: '', email: '', roles: [], enabled: true }
  showEdit.value = true
}
function openEdit(row: UserRow) {
  editing.value = row
  form.value = { username: row.username, nickname: row.nickname, email: row.email || '', roles: [...row.roles], enabled: row.enabled !== false }
  showEdit.value = true
}
async function onSave() {
  if (!form.value.username || !form.value.nickname) {
    ElMessage.warning('请填写用户名和昵称')
    return
  }
  saving.value = true
  try {
    ElMessage.success(editing.value ? '已保存(本地演示)' : '已创建(本地演示)')
    showEdit.value = false
    load()
  } finally {
    saving.value = false
  }
}
async function onDelete(row: UserRow) {
  await ElMessageBox.confirm(`确定要删除用户「${row.username}」吗?`, '提示', { type: 'warning' })
  ElMessage.success('已删除(本地演示)')
  load()
}
async function fetchCurrentProfile() {
  try { await authApi.getProfile() } catch { /* ignore */ }
}
onMounted(() => { load(); fetchCurrentProfile() })
</script>

<template>
  <div class="page-container">
    <ElCard shadow="never">
      <div class="page-header">
        <h2 class="page-title">用户管理</h2>
        <ElButton type="primary" :icon="Plus" @click="openCreate">新建用户</ElButton>
      </div>

      <div class="filter-bar">
        <ElInput v-model="keyword" placeholder="搜索用户名 / 昵称 / 邮箱" :prefix-icon="Search" clearable
          class="filter-search" @keyup.enter="onSearch" />
        <ElButton type="primary" plain @click="onSearch">查询</ElButton>
      </div>

      <ElTable v-loading="loading" :data="list" stripe>
        <ElTableColumn prop="username" label="用户名" width="140" />
        <ElTableColumn prop="nickname" label="昵称" min-width="140" />
        <ElTableColumn prop="email" label="邮箱" min-width="200" />
        <ElTableColumn label="角色" min-width="200">
          <template #default="{ row }">
            <ElTag v-for="r in (row as UserRow).roles" :key="r" size="small" class="role-tag">
              {{ allRoles.find((x) => x.value === r)?.label || r }}
            </ElTag>
          </template>
        </ElTableColumn>
        <ElTableColumn label="状态" width="100">
          <template #default="{ row }">
            <ElTag :type="(row as UserRow).enabled === false ? 'info' : 'success'" size="small">
              {{ (row as UserRow).enabled === false ? '禁用' : '正常' }}
            </ElTag>
          </template>
        </ElTableColumn>
        <ElTableColumn prop="createdAt" label="创建时间" width="180" />
        <ElTableColumn label="操作" width="160" fixed="right">
          <template #default="{ row }">
            <ElButton link type="primary" :icon="Edit" @click="openEdit(row as UserRow)" />
            <ElButton link type="danger" :icon="Delete" @click="onDelete(row as UserRow)" />
          </template>
        </ElTableColumn>
        <template #empty>
          <ElEmpty description="暂无用户" />
        </template>
      </ElTable>

      <div class="pagination-wrap">
        <ElPagination v-model:current-page="page" :page-size="size" :total="total"
          layout="total, prev, pager, next, jumper" @current-change="onPageChange" />
      </div>
    </ElCard>

    <ElDialog v-model="showEdit" :title="editing ? '编辑用户' : '新建用户'" width="480px" destroy-on-close>
      <ElForm :model="form" label-width="80px">
        <ElFormItem label="用户名" required>
          <ElInput v-model="form.username" :disabled="!!editing" />
        </ElFormItem>
        <ElFormItem label="昵称" required>
          <ElInput v-model="form.nickname" />
        </ElFormItem>
        <ElFormItem label="邮箱">
          <ElInput v-model="form.email" />
        </ElFormItem>
        <ElFormItem label="角色">
          <ElSelect v-model="form.roles" multiple style="width: 100%">
            <ElOption v-for="r in allRoles" :key="r.value" :label="r.label" :value="r.value" />
          </ElSelect>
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
.role-tag {
  margin-right: 4px;
}
</style>
