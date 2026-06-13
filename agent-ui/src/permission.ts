import router from './router'
import { useUserStore } from './stores/user'
import { ElMessage } from 'element-plus'

const WHITE_LIST = ['/login', '/register', '/forgot-password']

router.beforeEach(async (to, _from, next) => {
  const userStore = useUserStore()
  const token = userStore.token

  // Public pages — allow through
  if (WHITE_LIST.includes(to.path)) {
    if (token && to.path === '/login') {
      // Already logged in, redirect to home
      next('/')
    } else {
      next()
    }
    return
  }

  if (!token) {
    ElMessage.warning('请先登录')
    next({ path: '/login', query: { redirect: to.fullPath } })
    return
  }

  // Token present — make sure user info loaded
  if (!userStore.userInfo) {
    try {
      await userStore.fetchProfile()
    } catch (err) {
      console.error('[permission] fetch profile failed', err)
      userStore.logout()
      next({ path: '/login', query: { redirect: to.fullPath } })
      return
    }
  }

  next()
})

router.onError((error) => {
  console.error('[router] error', error)
  ElMessage.error('页面加载失败')
})
