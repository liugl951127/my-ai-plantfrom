import axios, {
  AxiosError,
  type AxiosInstance,
  type AxiosRequestConfig,
  type AxiosResponse,
  type InternalAxiosRequestConfig,
} from 'axios'
import { ElMessage, ElMessageBox } from 'element-plus'

/** Unified server response envelope */
export interface ApiResponse<T = unknown> {
  code: number
  message: string
  data: T
  traceId?: string
}

export interface PageResult<T = unknown> {
  list: T[]
  total: number
  page: number
  size: number
}

const TOKEN_KEY = 'agent_platform_token'

export const getToken = (): string | null => localStorage.getItem(TOKEN_KEY)
export const setToken = (token: string): void => localStorage.setItem(TOKEN_KEY, token)
export const clearToken = (): void => localStorage.removeItem(TOKEN_KEY)

const service: AxiosInstance = axios.create({
  baseURL: import.meta.env.VITE_API_BASE || '/api',
  timeout: 30000,
  withCredentials: false,
  headers: {
    'Content-Type': 'application/json;charset=UTF-8',
  },
})

// Request interceptor — inject token
service.interceptors.request.use(
  (config: InternalAxiosRequestConfig) => {
    const token = getToken()
    if (token && config.headers) {
      config.headers.Authorization = `Bearer ${token}`
    }
    return config
  },
  (error: AxiosError) => {
    console.error('[request] request error', error)
    return Promise.reject(error)
  },
)

// Response interceptor — unwrap envelope and handle errors
service.interceptors.response.use(
  (response: AxiosResponse<ApiResponse>) => {
    const res = response.data
    // Binary response (file download) — pass through
    if (response.config.responseType === 'blob') {
      return res as unknown as AxiosResponse
    }
    if (res.code === 0 || res.code === 200) {
      return res as unknown as AxiosResponse
    }

    // Auth failure
    if (res.code === 401 || res.code === 40101) {
      handleUnauthorized(res.message)
      return Promise.reject(new Error(res.message || '未登录'))
    }

    // Server declared error
    ElMessage.error(res.message || '请求失败')
    return Promise.reject(new Error(res.message || '请求失败'))
  },
  (error: AxiosError<ApiResponse>) => {
    const status = error.response?.status
    if (status === 401) {
      handleUnauthorized(error.response?.data?.message)
    } else if (status === 403) {
      ElMessage.error('没有访问权限')
    } else if (status === 404) {
      ElMessage.error('资源不存在')
    } else if (status === 500) {
      ElMessage.error('服务器内部错误')
    } else if (status === 502 || status === 503 || status === 504) {
      ElMessage.error('服务暂不可用，请稍后重试')
    } else if (error.code === 'ECONNABORTED') {
      ElMessage.error('请求超时')
    } else {
      ElMessage.error(error.message || '网络异常')
    }
    return Promise.reject(error)
  },
)

let unauthorizedHandled = false
function handleUnauthorized(message?: string): void {
  if (unauthorizedHandled) return
  unauthorizedHandled = true
  ElMessageBox.confirm(message || '登录状态已过期,请重新登录', '提示', {
    confirmButtonText: '重新登录',
    cancelButtonText: '取消',
    type: 'warning',
  })
    .then(() => {
      clearToken()
      window.location.href = '/login'
    })
    .catch(() => {
      // user cancelled — still force redirect next time
      clearToken()
    })
    .finally(() => {
      setTimeout(() => {
        unauthorizedHandled = false
      }, 1500)
    })
}

/** Typed request helper that returns the unwrapped data payload */
export function request<T = unknown>(config: AxiosRequestConfig): Promise<T> {
  return service.request<unknown, ApiResponse<T>>(config).then((res) => res.data as T)
}

export default service
