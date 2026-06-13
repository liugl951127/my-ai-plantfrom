import { request, type PageResult } from './request'

export type WorkflowStatus = 'draft' | 'published' | 'archived'

export interface WorkflowNode {
  id: string
  type: 'start' | 'llm' | 'tool' | 'condition' | 'code' | 'http' | 'end'
  label: string
  x: number
  y: number
  data?: Record<string, unknown>
}

export interface WorkflowEdge {
  id: string
  source: string
  target: string
  sourcePort?: string
  targetPort?: string
  label?: string
}

export interface Workflow {
  id: string
  name: string
  description?: string
  status: WorkflowStatus
  nodes: WorkflowNode[]
  edges: WorkflowEdge[]
  version: number
  ownerId: string
  createdAt: string
  updatedAt: string
}

export interface WorkflowCreatePayload {
  name: string
  description?: string
  nodes: WorkflowNode[]
  edges: WorkflowEdge[]
}

export const workflowApi = {
  list(params: { page?: number; size?: number; keyword?: string; status?: WorkflowStatus }) {
    return request<PageResult<Workflow>>({ url: '/workflows', method: 'GET', params })
  },
  detail(id: string) {
    return request<Workflow>({ url: `/workflows/${id}`, method: 'GET' })
  },
  create(payload: WorkflowCreatePayload) {
    return request<Workflow>({ url: '/workflows', method: 'POST', data: payload })
  },
  update(id: string, payload: Partial<WorkflowCreatePayload>) {
    return request<Workflow>({ url: `/workflows/${id}`, method: 'PUT', data: payload })
  },
  remove(id: string) {
    return request<void>({ url: `/workflows/${id}`, method: 'DELETE' })
  },
  publish(id: string) {
    return request<Workflow>({ url: `/workflows/${id}/publish`, method: 'POST' })
  },
  run(id: string, inputs: Record<string, unknown>) {
    return request<{ runId: string }>({
      url: `/workflows/${id}/run`,
      method: 'POST',
      data: { inputs },
    })
  },
}
