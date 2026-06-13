import { request, type PageResult } from './request'

export interface Conversation {
  id: string
  agentId: string
  agentName?: string
  title: string
  userId: string
  messageCount: number
  createdAt: string
  updatedAt: string
}

export interface ChatMessage {
  id: string
  conversationId: string
  role: 'user' | 'assistant' | 'system' | 'tool'
  content: string
  createdAt: string
  metadata?: Record<string, unknown>
}

export const conversationApi = {
  list(params: { page?: number; size?: number; agentId?: string }) {
    return request<PageResult<Conversation>>({ url: '/conversations', method: 'GET', params })
  },
  detail(id: string) {
    return request<Conversation>({ url: `/conversations/${id}`, method: 'GET' })
  },
  messages(conversationId: string) {
    return request<ChatMessage[]>({
      url: `/conversations/${conversationId}/messages`,
      method: 'GET',
    })
  },
  create(payload: { agentId: string; title?: string }) {
    return request<Conversation>({ url: '/conversations', method: 'POST', data: payload })
  },
  remove(id: string) {
    return request<void>({ url: `/conversations/${id}`, method: 'DELETE' })
  },
  rename(id: string, title: string) {
    return request<Conversation>({ url: `/conversations/${id}`, method: 'PUT', data: { title } })
  },
}
