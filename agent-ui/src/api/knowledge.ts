import { request, type PageResult } from './request'

export type KnowledgeStatus = 'building' | 'ready' | 'failed'

export interface KnowledgeBase {
  id: string
  name: string
  description?: string
  embeddingModelId: string
  documentCount: number
  chunkCount: number
  totalSize: number
  status: KnowledgeStatus
  ownerId: string
  createdAt: string
  updatedAt: string
}

export interface KnowledgeDocument {
  id: string
  knowledgeBaseId: string
  name: string
  size: number
  mimeType: string
  status: 'pending' | 'parsing' | 'chunked' | 'embedded' | 'failed'
  chunkCount: number
  errorMessage?: string
  createdAt: string
}

export const knowledgeApi = {
  listBases(params: { page?: number; size?: number; keyword?: string }) {
    return request<PageResult<KnowledgeBase>>({ url: '/knowledge/bases', method: 'GET', params })
  },
  createBase(payload: { name: string; description?: string; embeddingModelId: string }) {
    return request<KnowledgeBase>({ url: '/knowledge/bases', method: 'POST', data: payload })
  },
  removeBase(id: string) {
    return request<void>({ url: `/knowledge/bases/${id}`, method: 'DELETE' })
  },
  listDocuments(baseId: string, params: { page?: number; size?: number }) {
    return request<PageResult<KnowledgeDocument>>({
      url: `/knowledge/bases/${baseId}/documents`,
      method: 'GET',
      params,
    })
  },
  removeDocument(baseId: string, docId: string) {
    return request<void>({
      url: `/knowledge/bases/${baseId}/documents/${docId}`,
      method: 'DELETE',
    })
  },
  uploadDocument(baseId: string, file: File, onProgress?: (percent: number) => void) {
    const fd = new FormData()
    fd.append('file', file)
    return request<KnowledgeDocument>({
      url: `/knowledge/bases/${baseId}/documents`,
      method: 'POST',
      data: fd,
      headers: { 'Content-Type': 'multipart/form-data' },
      onUploadProgress: (e) => {
        if (onProgress && e.total) {
          onProgress(Math.round((e.loaded * 100) / e.total))
        }
      },
    })
  },
}
