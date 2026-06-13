import { request, type PageResult } from './request'

export type ModelProvider =
  | 'openai'
  | 'anthropic'
  | 'gemini'
  | 'qwen'
  | 'deepseek'
  | 'ollama'
  | 'custom'

export interface ModelConfig {
  id: string
  name: string
  displayName: string
  provider: ModelProvider
  endpoint?: string
  apiKey?: string
  modelType: 'chat' | 'embedding' | 'rerank'
  maxContextTokens: number
  enabled: boolean
  description?: string
  createdAt: string
  updatedAt: string
}

export interface ModelConfigCreatePayload {
  name: string
  displayName: string
  provider: ModelProvider
  endpoint?: string
  apiKey?: string
  modelType: 'chat' | 'embedding' | 'rerank'
  maxContextTokens: number
  description?: string
  enabled?: boolean
}

export const modelApi = {
  list(params: { page?: number; size?: number; provider?: ModelProvider; modelType?: string }) {
    return request<PageResult<ModelConfig>>({ url: '/models', method: 'GET', params })
  },
  detail(id: string) {
    return request<ModelConfig>({ url: `/models/${id}`, method: 'GET' })
  },
  create(payload: ModelConfigCreatePayload) {
    return request<ModelConfig>({ url: '/models', method: 'POST', data: payload })
  },
  update(id: string, payload: Partial<ModelConfigCreatePayload>) {
    return request<ModelConfig>({ url: `/models/${id}`, method: 'PUT', data: payload })
  },
  remove(id: string) {
    return request<void>({ url: `/models/${id}`, method: 'DELETE' })
  },
  testConnection(id: string) {
    return request<{ ok: boolean; latencyMs: number; message?: string }>({
      url: `/models/${id}/test`,
      method: 'POST',
    })
  },
}
