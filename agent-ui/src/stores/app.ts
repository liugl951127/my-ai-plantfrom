import { defineStore } from 'pinia'
import { ref } from 'vue'

export type ThemeMode = 'light' | 'dark'

const SIDEBAR_KEY = 'agent_platform_sidebar_collapsed'
const THEME_KEY = 'agent_platform_theme'

export const useAppStore = defineStore('app', () => {
  const sidebarCollapsed = ref<boolean>(localStorage.getItem(SIDEBAR_KEY) === '1')
  const theme = ref<ThemeMode>(
    (localStorage.getItem(THEME_KEY) as ThemeMode) || 'light',
  )
  const pageLoading = ref<boolean>(false)
  const breadcrumbs = ref<{ title: string; path?: string }[]>([])

  function toggleSidebar() {
    sidebarCollapsed.value = !sidebarCollapsed.value
    localStorage.setItem(SIDEBAR_KEY, sidebarCollapsed.value ? '1' : '0')
  }

  function setTheme(mode: ThemeMode) {
    theme.value = mode
    localStorage.setItem(THEME_KEY, mode)
    document.documentElement.classList.toggle('dark', mode === 'dark')
  }

  function setPageLoading(loading: boolean) {
    pageLoading.value = loading
  }

  function setBreadcrumbs(items: { title: string; path?: string }[]) {
    breadcrumbs.value = items
  }

  return {
    sidebarCollapsed,
    theme,
    pageLoading,
    breadcrumbs,
    toggleSidebar,
    setTheme,
    setPageLoading,
    setBreadcrumbs,
  }
})
