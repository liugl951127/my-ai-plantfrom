import { createRouter, createWebHistory, type RouteRecordRaw } from 'vue-router'

const routes: RouteRecordRaw[] = [
  {
    path: '/',
    component: () => import('@/layouts/DefaultLayout.vue'),
    redirect: '/dashboard',
    children: [
      {
        path: 'dashboard',
        name: 'Dashboard',
        component: () => import('@/views/Dashboard.vue'),
        meta: { title: '工作台', icon: 'Odometer' },
      },
      {
        path: 'agents',
        name: 'AgentList',
        component: () => import('@/views/agent/AgentList.vue'),
        meta: { title: '智能体', icon: 'Avatar' },
      },
      {
        path: 'agents/new',
        name: 'AgentCreate',
        component: () => import('@/views/agent/AgentEditor.vue'),
        meta: { title: '新建智能体', activeMenu: '/agents' },
      },
      {
        path: 'agents/:id/edit',
        name: 'AgentEdit',
        component: () => import('@/views/agent/AgentEditor.vue'),
        meta: { title: '编辑智能体', activeMenu: '/agents' },
        props: true,
      },
      {
        path: 'agents/:id/debug',
        name: 'AgentDebug',
        component: () => import('@/views/agent/AgentDebug.vue'),
        meta: { title: '调试智能体', activeMenu: '/agents' },
        props: true,
      },
      {
        path: 'conversations',
        name: 'Conversations',
        component: () => import('@/views/conversation/ChatWindow.vue'),
        meta: { title: '对话', icon: 'ChatDotRound' },
      },
      {
        path: 'conversations/:id',
        name: 'ConversationDetail',
        component: () => import('@/views/conversation/ChatWindow.vue'),
        meta: { title: '对话详情', activeMenu: '/conversations' },
        props: true,
      },
      {
        path: 'workflows',
        name: 'WorkflowList',
        component: () => import('@/views/workflow/WorkflowList.vue'),
        meta: { title: '工作流', icon: 'Share' },
      },
      {
        path: 'workflows/new',
        name: 'WorkflowCreate',
        component: () => import('@/views/workflow/WorkflowDesign.vue'),
        meta: { title: '新建工作流', activeMenu: '/workflows' },
      },
      {
        path: 'workflows/:id',
        name: 'WorkflowDesign',
        component: () => import('@/views/workflow/WorkflowDesign.vue'),
        meta: { title: '设计工作流', activeMenu: '/workflows' },
        props: true,
      },
      {
        path: 'knowledge',
        name: 'KnowledgeList',
        component: () => import('@/views/knowledge/KnowledgeList.vue'),
        meta: { title: '知识库', icon: 'Files' },
      },
      {
        path: 'knowledge/:id',
        name: 'KnowledgeDetail',
        component: () => import('@/views/knowledge/KnowledgeDetail.vue'),
        meta: { title: '知识库详情', activeMenu: '/knowledge' },
        props: true,
      },
      {
        path: 'models',
        name: 'ModelConfig',
        component: () => import('@/views/model/ModelConfig.vue'),
        meta: { title: '模型配置', icon: 'Cpu' },
      },
      {
        path: 'system/users',
        name: 'SystemUsers',
        component: () => import('@/views/system/User.vue'),
        meta: { title: '用户管理', icon: 'User' },
      },
      {
        path: 'system/roles',
        name: 'SystemRoles',
        component: () => import('@/views/system/Role.vue'),
        meta: { title: '角色管理', icon: 'UserFilled' },
      },
    ],
  },
  {
    path: '/login',
    component: () => import('@/layouts/AuthLayout.vue'),
    children: [
      {
        path: '',
        name: 'Login',
        component: () => import('@/views/auth/Login.vue'),
        meta: { title: '登录' },
      },
    ],
  },
  {
    path: '/:pathMatch(.*)*',
    name: 'NotFound',
    component: () => import('@/views/auth/Login.vue'),
    meta: { title: '页面未找到' },
  },
]

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes,
  scrollBehavior() {
    return { top: 0 }
  },
})

router.afterEach((to) => {
  const baseTitle = import.meta.env.VITE_APP_TITLE || 'My AI Platform'
  const pageTitle = (to.meta?.title as string) || ''
  document.title = pageTitle ? `${pageTitle} - ${baseTitle}` : baseTitle
})

export default router
