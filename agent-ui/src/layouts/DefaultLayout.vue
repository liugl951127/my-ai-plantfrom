<script setup lang="ts">
import { computed } from 'vue'
import { useRoute, useRouter, RouterView } from 'vue-router'
import {
  ElMenu,
  ElMenuItem,
  ElSubMenu,
  ElIcon,
  ElDropdown,
  ElDropdownMenu,
  ElDropdownItem,
  ElAvatar,
  ElBreadcrumb,
  ElBreadcrumbItem,
  ElHeader,
  ElAside,
  ElContainer,
  ElMain,
  ElTag,
} from 'element-plus'
import {
  Expand,
  Fold,
  User as UserIcon,
  SwitchButton,
  Setting,
  HomeFilled,
} from '@element-plus/icons-vue'
import { useAppStore } from '@/stores/app'
import { useUserStore } from '@/stores/user'

const isDev = import.meta.env.DEV

const appStore = useAppStore()
const userStore = useUserStore()
const route = useRoute()
const router = useRouter()

interface MenuItem {
  path: string
  title: string
  icon?: string
  children?: MenuItem[]
}

const menus: MenuItem[] = [
  { path: '/dashboard', title: '工作台', icon: 'Odometer' },
  { path: '/agents', title: '智能体', icon: 'Avatar' },
  { path: '/conversations', title: '对话', icon: 'ChatDotRound' },
  { path: '/workflows', title: '工作流', icon: 'Share' },
  { path: '/knowledge', title: '知识库', icon: 'Files' },
  { path: '/models', title: '模型配置', icon: 'Cpu' },
  {
    path: '/system',
    title: '系统管理',
    icon: 'Tools',
    children: [
      { path: '/system/users', title: '用户管理', icon: 'User' },
      { path: '/system/roles', title: '角色管理', icon: 'UserFilled' },
    ],
  },
]

const activeMenu = computed(() => {
  const meta = route.meta?.activeMenu as string | undefined
  return meta || route.path
})

const breadcrumbs = computed(() => {
  const matched = route.matched.filter((m) => m.meta?.title)
  return matched.map((m) => ({
    title: m.meta.title as string,
    path: m.path,
  }))
})

const collapsed = computed(() => appStore.sidebarCollapsed)
const userInitial = computed(() => {
  const name = userStore.userInfo?.nickname || userStore.userInfo?.username || 'U'
  return name.slice(0, 1).toUpperCase()
})

function handleMenuSelect(index: string) {
  router.push(index)
}

function goHome() {
  router.push('/dashboard')
}

const handleUserCommand = async (command: string) => {
  if (command === 'logout') {
    await userStore.logout()
    router.push('/login')
  } else if (command === 'profile') {
    router.push('/dashboard')
  }
}
</script>

<template>
  <ElContainer class="layout">
    <ElAside :width="collapsed ? '64px' : '220px'" class="layout-aside">
      <div class="logo" @click="goHome">
        <img src="data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 32 32'><circle cx='16' cy='16' r='14' fill='%23409eff'/><text x='16' y='22' text-anchor='middle' font-size='18' fill='white' font-family='sans-serif'>A</text></svg>" alt="logo" />
        <span v-show="!collapsed" class="logo-text">My AI Platform</span>
      </div>
      <ElMenu
        :default-active="activeMenu"
        :collapse="collapsed"
        :collapse-transition="false"
        background-color="#001428"
        text-color="#c0d3e8"
        active-text-color="#ffffff"
        @select="handleMenuSelect"
      >
        <template v-for="item in menus" :key="item.path">
          <ElSubMenu v-if="item.children && item.children.length" :index="item.path">
            <template #title>
              <ElIcon><component :is="item.icon" /></ElIcon>
              <span>{{ item.title }}</span>
            </template>
            <ElMenuItem v-for="c in item.children" :key="c.path" :index="c.path">
              <ElIcon><component :is="c.icon" /></ElIcon>
              <template #title>{{ c.title }}</template>
            </ElMenuItem>
          </ElSubMenu>
          <ElMenuItem v-else :index="item.path">
            <ElIcon><component :is="item.icon" /></ElIcon>
            <template #title>{{ item.title }}</template>
          </ElMenuItem>
        </template>
      </ElMenu>
    </ElAside>

    <ElContainer>
      <ElHeader class="layout-header">
        <div class="header-left">
          <ElIcon class="collapse-btn" :size="20" @click="appStore.toggleSidebar()">
            <component :is="collapsed ? Expand : Fold" />
          </ElIcon>
          <ElBreadcrumb separator="/">
            <ElBreadcrumbItem :to="{ path: '/dashboard' }">
              <ElIcon><HomeFilled /></ElIcon>
            </ElBreadcrumbItem>
            <ElBreadcrumbItem v-for="b in breadcrumbs" :key="b.path" :to="{ path: b.path }">
              {{ b.title }}
            </ElBreadcrumbItem>
          </ElBreadcrumb>
        </div>
        <div class="header-right">
          <ElTag v-if="isDev" type="warning" size="small" effect="plain">DEV</ElTag>
          <ElDropdown trigger="click" @command="handleUserCommand">
            <span class="user-trigger">
              <ElAvatar :size="32" class="user-avatar">{{ userInitial }}</ElAvatar>
              <span class="username">
                {{ userStore.userInfo?.nickname || userStore.userInfo?.username || '未登录' }}
              </span>
            </span>
            <template #dropdown>
              <ElDropdownMenu>
                <ElDropdownItem command="profile">
                  <ElIcon><UserIcon /></ElIcon> 个人信息
                </ElDropdownItem>
                <ElDropdownItem command="settings">
                  <ElIcon><Setting /></ElIcon> 设置
                </ElDropdownItem>
                <ElDropdownItem divided command="logout">
                  <ElIcon><SwitchButton /></ElIcon> 退出登录
                </ElDropdownItem>
              </ElDropdownMenu>
            </template>
          </ElDropdown>
        </div>
      </ElHeader>
      <ElMain class="layout-main">
        <RouterView v-slot="{ Component, route: r }">
          <transition name="fade" mode="out-in">
            <component :is="Component" :key="r.fullPath" />
          </transition>
        </RouterView>
      </ElMain>
    </ElContainer>
  </ElContainer>
</template>

<style scoped lang="scss">
.layout {
  height: 100vh;
}
.layout-aside {
  background: #001428;
  transition: width 0.2s;
  overflow-x: hidden;
  :deep(.el-menu) {
    border-right: none;
  }
}
.logo {
  height: 56px;
  display: flex;
  align-items: center;
  padding: 0 16px;
  color: #fff;
  font-weight: 600;
  cursor: pointer;
  user-select: none;
  img {
    width: 32px;
    height: 32px;
  }
  .logo-text {
    margin-left: 10px;
    font-size: 16px;
    white-space: nowrap;
  }
}
.layout-header {
  background: #fff;
  border-bottom: 1px solid $border-color;
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 0 16px;
  height: 56px;
}
.header-left,
.header-right {
  display: flex;
  align-items: center;
  gap: 16px;
}
.collapse-btn {
  cursor: pointer;
  color: $text-regular;
  &:hover {
    color: $primary-color;
  }
}
.user-trigger {
  display: flex;
  align-items: center;
  gap: 8px;
  cursor: pointer;
  padding: 4px 8px;
  border-radius: 4px;
  &:hover {
    background: $bg-color;
  }
}
.user-avatar {
  background: $primary-color;
  color: #fff;
  font-weight: 600;
}
.layout-main {
  background: $bg-color;
  padding: 0;
  overflow: auto;
}
</style>
