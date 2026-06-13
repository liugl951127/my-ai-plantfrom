<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, ref, watch } from 'vue'
import { ElButton, ElInput, ElScrollbar, ElTag, ElMessage } from 'element-plus'
import { Promotion, Refresh, VideoPause } from '@element-plus/icons-vue'
import { getToken } from '@/api/request'

interface ChatMessage {
  id: string
  role: 'user' | 'assistant' | 'system'
  content: string
  thinking?: boolean
  createdAt: string
}

const props = withDefaults(
  defineProps<{
    agentId?: string
    conversationId?: string
    systemPrompt?: string
    placeholder?: string
  }>(),
  { placeholder: '输入消息,Enter 发送,Shift+Enter 换行' },
)

const emit = defineEmits<{
  (e: 'finished', payload: { message: ChatMessage }): void
}>()

const messages = ref<ChatMessage[]>([])
const input = ref('')
const streaming = ref(false)
const scroller = ref<InstanceType<typeof ElScrollbar> | null>(null)
const messagesRef = ref<HTMLElement | null>(null)

let abortController: AbortController | null = null
const canSend = computed(() => !streaming.value && input.value.trim().length > 0)

function scrollToBottom(smooth = true) {
  nextTick(() => {
    const el = messagesRef.value?.querySelector('.el-scrollbar__wrap') as HTMLElement | null
    if (el) el.scrollTo({ top: el.scrollHeight, behavior: smooth ? 'smooth' : 'auto' })
  })
}

function genId() {
  return `m-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`
}

async function send() {
  if (!canSend.value) return
  const userMsg: ChatMessage = {
    id: genId(),
    role: 'user',
    content: input.value.trim(),
    createdAt: new Date().toISOString(),
  }
  messages.value.push(userMsg)
  const assistantId = genId()
  messages.value.push({ id: assistantId, role: 'assistant', content: '', thinking: true, createdAt: new Date().toISOString() })
  input.value = ''
  streaming.value = true
  scrollToBottom()
  abortController = new AbortController()
  try {
    const baseURL = import.meta.env.VITE_API_BASE || '/api'
    const url = `${baseURL}/chat/stream`
    const token = getToken()
    const payload = {
      agentId: props.agentId,
      conversationId: props.conversationId,
      systemPrompt: props.systemPrompt,
      message: userMsg.content,
    }
    const res = await fetch(url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Accept: 'text/event-stream',
        ...(token ? { Authorization: `Bearer ${token}` } : {}),
      },
      body: JSON.stringify(payload),
      signal: abortController.signal,
    })
    if (!res.ok || !res.body) throw new Error(`HTTP ${res.status}`)
    await consumeSse(res.body, (chunk) => {
      const target = messages.value.find((m) => m.id === assistantId)
      if (!target) return
      target.thinking = false
      target.content += chunk
      scrollToBottom(false)
    })
  } catch (err) {
    if ((err as Error).name === 'AbortError') {
      const target = messages.value.find((m) => m.id === assistantId)
      if (target) target.content += '\n[已停止]'
    } else {
      console.error('[SseChat] stream error', err)
      ElMessage.error('对话失败,请稍后重试')
      const target = messages.value.find((m) => m.id === assistantId)
      if (target) {
        target.thinking = false
        target.content = target.content || '抱歉,出错了。'
      }
    }
  } finally {
    streaming.value = false
    abortController = null
    const finalMsg = messages.value.find((m) => m.id === assistantId)
    if (finalMsg) emit('finished', { message: finalMsg })
    scrollToBottom()
  }
}

function stop() { abortController?.abort() }
function reset() {
  if (streaming.value) return
  messages.value = []
  input.value = ''
}

/**
 * Consume an SSE stream. Handles `data: <json>\n\n` frames; tolerates both
 * single-line and multi-line `data:` fields. Stops cleanly on `event: done`
 * or `data: [DONE]`.
 */
async function consumeSse(
  body: ReadableStream<Uint8Array>,
  onChunk: (text: string) => void,
): Promise<void> {
  const reader = body.getReader()
  const decoder = new TextDecoder('utf-8')
  let buffer = ''
  for (;;) {
    const { value, done } = await reader.read()
    if (done) break
    buffer += decoder.decode(value, { stream: true })
    let sepIdx: number
    while ((sepIdx = buffer.indexOf('\n\n')) !== -1) {
      const frame = buffer.slice(0, sepIdx)
      buffer = buffer.slice(sepIdx + 2)
      const lines = frame.split('\n')
      let event = 'message'
      const dataLines: string[] = []
      for (const line of lines) {
        if (!line) continue
        if (line.startsWith(':')) continue
        const idx = line.indexOf(':')
        const field = idx === -1 ? line : line.slice(0, idx)
        const value = idx === -1 ? '' : line.slice(idx + 1).trimStart()
        if (field === 'event') event = value
        else if (field === 'data') dataLines.push(value)
      }
      const data = dataLines.join('\n')
      if (!data) continue
      if (data === '[DONE]' || event === 'done') {
        try { reader.cancel() } catch { /* noop */ }
        return
      }
      try {
        const parsed = JSON.parse(data) as { content?: string; delta?: string; error?: string }
        if (parsed.error) onChunk(`\n[错误] ${parsed.error}`)
        else {
          const text = parsed.content ?? parsed.delta ?? ''
          if (text) onChunk(text)
        }
      } catch {
        onChunk(data)
      }
    }
  }
}

function onKeydown(e: Event) {
  const ke = e as KeyboardEvent
  if (ke.key === 'Enter' && !ke.shiftKey) {
    e.preventDefault()
    send()
  }
}

watch(
  () => [props.agentId, props.conversationId],
  () => { reset() },
)

onBeforeUnmount(() => { abortController?.abort() })
</script>

<template>
  <div class="sse-chat">
    <div ref="messagesRef" class="sse-messages">
      <ElScrollbar ref="scroller" height="100%">
        <div v-if="!messages.length" class="empty-hint">
          <p>👋 开始与智能体对话吧</p>
          <p class="sub">支持流式输出,实时查看回复</p>
        </div>
        <div v-for="m in messages" :key="m.id" class="msg-row" :class="`msg-${m.role}`">
          <div class="msg-avatar">
            <span v-if="m.role === 'user'">U</span>
            <span v-else>A</span>
          </div>
          <div class="msg-body">
            <div class="msg-meta">
              <span class="msg-role">{{ m.role === 'user' ? '我' : '智能体' }}</span>
              <ElTag v-if="m.thinking" size="small" type="info">正在思考…</ElTag>
            </div>
            <div class="msg-content">
              <span v-if="m.content">{{ m.content }}</span>
              <span v-else-if="m.thinking" class="thinking-dot">
                <span></span><span></span><span></span>
              </span>
            </div>
          </div>
        </div>
      </ElScrollbar>
    </div>

    <div class="sse-input">
      <ElInput v-model="input" type="textarea" :rows="2" :placeholder="placeholder"
        :disabled="streaming" resize="none" @keydown="onKeydown" />
      <div class="sse-actions">
        <ElButton text :icon="Refresh" :disabled="streaming" @click="reset">清空</ElButton>
        <ElButton v-if="streaming" type="danger" :icon="VideoPause" @click="stop">停止</ElButton>
        <ElButton v-else type="primary" :icon="Promotion" :disabled="!canSend" @click="send">发送</ElButton>
      </div>
    </div>
  </div>
</template>

<style scoped lang="scss">
.sse-chat {
  display: flex;
  flex-direction: column;
  height: 100%;
  background: #fff;
  border-radius: 6px;
  overflow: hidden;
}
.sse-messages {
  flex: 1;
  min-height: 0;
  padding: 16px;
  overflow: hidden;
}
.empty-hint {
  text-align: center;
  padding: 80px 20px;
  color: $text-secondary;
  p { margin: 4px 0; }
  .sub { font-size: 12px; }
}
.msg-row {
  display: flex;
  gap: 10px;
  margin-bottom: 16px;
}
.msg-avatar {
  flex: 0 0 32px;
  width: 32px;
  height: 32px;
  border-radius: 50%;
  background: $primary-color;
  color: #fff;
  display: flex;
  align-items: center;
  justify-content: center;
  font-weight: 600;
  font-size: 13px;
}
.msg-user .msg-avatar { background: #67c23a; }
.msg-body { flex: 1; min-width: 0; }
.msg-meta {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 4px;
  font-size: 12px;
  color: $text-secondary;
}
.msg-content {
  background: $bg-color;
  border-radius: 6px;
  padding: 10px 12px;
  white-space: pre-wrap;
  word-break: break-word;
  font-size: 14px;
  line-height: 1.6;
}
.msg-user .msg-content { background: #e8f4ff; color: $text-primary; }
.thinking-dot {
  display: inline-flex;
  gap: 3px;
  span {
    width: 6px;
    height: 6px;
    border-radius: 50%;
    background: $primary-color;
    animation: pulse 1.2s ease-in-out infinite;
    &:nth-child(2) { animation-delay: 0.15s; }
    &:nth-child(3) { animation-delay: 0.3s; }
  }
}
@keyframes pulse {
  0%, 80%, 100% { transform: scale(0.6); opacity: 0.4; }
  40% { transform: scale(1); opacity: 1; }
}
.sse-input {
  border-top: 1px solid $border-color;
  padding: 12px;
  background: #fff;
}
.sse-actions {
  display: flex;
  justify-content: flex-end;
  gap: 8px;
  margin-top: 8px;
}
</style>
