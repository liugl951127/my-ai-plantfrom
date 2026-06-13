import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { authApi, type LoginParams, type UserInfo } from '@/api/auth'
import { clearToken, getToken } from '@/api/request'

export const useUserStore = defineStore('user', () => {
  const token = ref<string | null>(getToken())
  const userInfo = ref<UserInfo | null>(null)

  const isLoggedIn = computed(() => !!token.value)
  const roles = computed(() => userInfo.value?.roles ?? [])
  const permissions = computed(() => userInfo.value?.permissions ?? [])

  async function login(payload: LoginParams) {
    const res = await authApi.login(payload)
    token.value = res.token
    userInfo.value = res.user
    return res
  }

  async function fetchProfile() {
    const profile = await authApi.getProfile()
    userInfo.value = profile
    return profile
  }

  async function logout() {
    try {
      await authApi.logout()
    } catch (err) {
      console.warn('[user] logout api failed, clearing local state anyway', err)
    } finally {
      token.value = null
      userInfo.value = null
      clearToken()
    }
  }

  function hasPermission(perm: string): boolean {
    if (!userInfo.value) return false
    if (userInfo.value.roles?.includes('admin')) return true
    return userInfo.value.permissions?.includes(perm) ?? false
  }

  return {
    token,
    userInfo,
    isLoggedIn,
    roles,
    permissions,
    login,
    logout,
    fetchProfile,
    hasPermission,
  }
})
