import { request, getToken, setToken, clearToken } from './request'

export interface LoginParams {
  username: string
  password: string
  captcha?: string
  remember?: boolean
}

export interface UserInfo {
  id: string
  username: string
  nickname: string
  email?: string
  avatar?: string
  roles: string[]
  permissions: string[]
}

export interface LoginResult {
  token: string
  expiresIn: number
  user: UserInfo
}

export const authApi = {
  login(data: LoginParams): Promise<LoginResult> {
    return request<LoginResult>({
      url: '/auth/login',
      method: 'POST',
      data,
    }).then((res) => {
      setToken(res.token)
      return res
    })
  },

  logout(): Promise<void> {
    return request<void>({
      url: '/auth/logout',
      method: 'POST',
    }).finally(() => {
      clearToken()
    })
  },

  getProfile(): Promise<UserInfo> {
    return request<UserInfo>({ url: '/auth/profile', method: 'GET' })
  },

  changePassword(payload: { oldPassword: string; newPassword: string }): Promise<void> {
    return request<void>({
      url: '/auth/password',
      method: 'PUT',
      data: payload,
    })
  },

  refreshToken(): Promise<{ token: string; expiresIn: number }> {
    return request<{ token: string; expiresIn: number }>({
      url: '/auth/refresh',
      method: 'POST',
      headers: { Authorization: `Bearer ${getToken()}` },
    }).then((res) => {
      setToken(res.token)
      return res
    })
  },
}
