import { request, type PageResult } from './request'

export type AgentStatus = 'draft' | 'published' | 'archived'

export interface Agent {
  id: string
  name: string
  description?: string
  avatar?: string
  systemPrompt: string
  modelId: string
  tools: string[]
  knowledgeBaseIds: string[]
  status: AgentStatus
  ownerId: string
  createdAt: string
  updatedAt: string
}

export interface AgentCreatePayload {
  name: string
  description?: string
  systemPrompt: string
  modelId: string
  tools?: string[]
  knowledgeBaseIds?: string[]
}

export interface AgentDebugMessage {
  role: 'system' | 'user' | 'assistant'
  content: string
}

export const agentApi = {
  list(params: { page?: number; size?: number; keyword?: string; status?: AgentStatus }) {
    return request<PageResult<Agent>>({ url: '/agents', method: 'GET', params })
  },
  detail(id: string) {
    return request<Agent>({ url: `/agents/${id}`, method: 'GET' })
  },
  create(payload: AgentCreatePayload) {
    return request<Agent>({ url: '/agents', method: 'POST', data: payload })
  },
  update(id: string, payload: Partial<AgentCreatePayload>) {
    return request<Agent>({ url: `/agents/${id}`, method: 'PUT', data: payload })
  },
  remove(id: string) {
    return request<void>({ url: `/agents/${id}`, method: 'DELETE' })
  },
  publish(id: string) {
    return request<Agent>({ url: `/agents/${id}/publish`, method: 'POST' })
  },
  archive(id: string) {
    return request<Agent>({ url: `/agents/${id}/archive`, method: 'POST' })
  },
  debug(id: string, messages: AgentDebugMessage[]) {
    return request<{ taskId: string }>({
      url: `/agents/${id}/debug`,
      method: 'POST',
      data: { messages },
    })
  },
}
