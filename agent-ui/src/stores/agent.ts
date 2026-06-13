import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import {
  agentApi,
  type Agent,
  type AgentStatus,
  type AgentCreatePayload,
  type AgentDebugMessage,
} from '@/api/agent'

export const useAgentStore = defineStore('agent', () => {
  const list = ref<Agent[]>([])
  const total = ref<number>(0)
  const current = ref<Agent | null>(null)
  const loading = ref<boolean>(false)
  const debugMessages = ref<AgentDebugMessage[]>([])

  const draftCount = computed(() => list.value.filter((a) => a.status === 'draft').length)
  const publishedCount = computed(() => list.value.filter((a) => a.status === 'published').length)

  async function fetchList(params?: {
    page?: number
    size?: number
    keyword?: string
    status?: AgentStatus
  }) {
    loading.value = true
    try {
      const res = await agentApi.list(params ?? {})
      list.value = res.list
      total.value = res.total
    } finally {
      loading.value = false
    }
  }

  async function fetchDetail(id: string) {
    current.value = await agentApi.detail(id)
    return current.value
  }

  async function create(payload: AgentCreatePayload) {
    const agent = await agentApi.create(payload)
    list.value.unshift(agent)
    total.value += 1
    return agent
  }

  async function update(id: string, payload: Partial<AgentCreatePayload>) {
    const agent = await agentApi.update(id, payload)
    if (current.value?.id === id) current.value = agent
    const idx = list.value.findIndex((a) => a.id === id)
    if (idx >= 0) list.value[idx] = agent
    return agent
  }

  async function remove(id: string) {
    await agentApi.remove(id)
    list.value = list.value.filter((a) => a.id !== id)
    total.value = Math.max(0, total.value - 1)
    if (current.value?.id === id) current.value = null
  }

  function pushDebugMessage(msg: AgentDebugMessage) {
    debugMessages.value.push(msg)
  }

  function clearDebugMessages() {
    debugMessages.value = []
  }

  return {
    list,
    total,
    current,
    loading,
    debugMessages,
    draftCount,
    publishedCount,
    fetchList,
    fetchDetail,
    create,
    update,
    remove,
    pushDebugMessage,
    clearDebugMessages,
  }
})
