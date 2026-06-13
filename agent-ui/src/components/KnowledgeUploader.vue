<script setup lang="ts">
import { ref } from 'vue'
import { ElButton, ElIcon, ElProgress, ElMessage } from 'element-plus'
import { UploadFilled, Document } from '@element-plus/icons-vue'

const props = withDefaults(
  defineProps<{
    accept?: string
    multiple?: boolean
    loading?: boolean
    maxSizeMB?: number
  }>(),
  {
    accept: '.pdf,.doc,.docx,.txt,.md,.csv,.xlsx,.xls,.pptx,.html,.json',
    multiple: true,
    maxSizeMB: 50,
  },
)

const emit = defineEmits<{
  (e: 'upload', file: File): void
  (e: 'error', message: string): void
}>()

const dragOver = ref(false)
const fileInput = ref<HTMLInputElement | null>(null)
const fileList = ref<{ file: File; progress: number; status: 'pending' | 'uploading' | 'done' | 'error'; error?: string }[]>([])

function openPicker() { fileInput.value?.click() }
function onPick(e: Event) {
  const target = e.target as HTMLInputElement
  if (!target.files) return
  handleFiles(Array.from(target.files))
  target.value = ''
}
function onDrop(e: DragEvent) {
  dragOver.value = false
  if (!e.dataTransfer) return
  handleFiles(Array.from(e.dataTransfer.files))
}
function handleFiles(files: File[]) {
  for (const f of files) {
    if (f.size > props.maxSizeMB * 1024 * 1024) {
      const msg = `${f.name} 超过 ${props.maxSizeMB}MB 限制`
      ElMessage.warning(msg)
      emit('error', msg)
      continue
    }
    fileList.value.push({ file: f, progress: 0, status: 'pending' })
    uploadOne(f, fileList.value.length - 1)
  }
}
async function uploadOne(file: File, index: number) {
  const item = fileList.value[index]
  if (!item) return
  item.status = 'uploading'
  const start = Date.now()
  const tick = setInterval(() => {
    const elapsed = Date.now() - start
    item.progress = Math.min(90, Math.floor((elapsed / 1500) * 90))
  }, 100)
  try {
    emit('upload', file)
    await new Promise((r) => setTimeout(r, 300))
    item.progress = 100
    item.status = 'done'
  } catch (err) {
    item.status = 'error'
    item.error = (err as Error).message || '上传失败'
  } finally {
    clearInterval(tick)
    setTimeout(() => {
      const idx = fileList.value.findIndex((x) => x.file === file)
      if (idx >= 0 && fileList.value[idx].status === 'done') {
        fileList.value.splice(idx, 1)
      }
    }, 2000)
  }
}
function removeItem(file: File) {
  fileList.value = fileList.value.filter((x) => x.file !== file)
}
function formatSize(bytes: number) {
  if (bytes < 1024) return `${bytes} B`
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`
  return `${(bytes / 1024 / 1024).toFixed(2)} MB`
}
</script>

<template>
  <div class="knowledge-uploader">
    <div class="dropzone" :class="{ over: dragOver, disabled: loading }" @click="openPicker"
      @dragover.prevent="dragOver = true" @dragleave.prevent="dragOver = false" @drop.prevent="onDrop">
      <ElIcon class="upload-icon" :size="40"><UploadFilled /></ElIcon>
      <p class="dropzone-title">
        <template v-if="loading">上传中…</template>
        <template v-else>点击或拖拽文件到此处上传</template>
      </p>
      <p class="dropzone-hint">支持 {{ accept }} 格式,单个文件不超过 {{ maxSizeMB }}MB</p>
      <input ref="fileInput" type="file" :accept="accept" :multiple="multiple" hidden @change="onPick" />
    </div>

    <ul v-if="fileList.length" class="file-list">
      <li v-for="item in fileList" :key="item.file.name" class="file-item">
        <ElIcon class="file-icon"><Document /></ElIcon>
        <div class="file-info">
          <div class="file-name">
            {{ item.file.name }}
            <span class="file-size">({{ formatSize(item.file.size) }})</span>
          </div>
          <ElProgress :percentage="item.progress"
            :status="item.status === 'error' ? 'exception' : item.status === 'done' ? 'success' : ''"
            :stroke-width="4" />
          <div v-if="item.error" class="file-error">{{ item.error }}</div>
        </div>
        <ElButton text type="danger" size="small" @click="removeItem(item.file)">移除</ElButton>
      </li>
    </ul>
  </div>
</template>

<style scoped lang="scss">
.knowledge-uploader { width: 100%; }
.dropzone {
  border: 2px dashed $border-color;
  border-radius: 8px;
  padding: 24px;
  text-align: center;
  cursor: pointer;
  background: #fafbfc;
  transition: all 0.2s;
  &:hover { border-color: $primary-color; background: #f0f7ff; }
  &.over { border-color: $primary-color; background: #e6f0ff; }
  &.disabled { cursor: not-allowed; opacity: 0.7; }
}
.upload-icon { color: $primary-color; margin-bottom: 6px; }
.dropzone-title { font-size: 14px; font-weight: 500; margin: 0; color: $text-primary; }
.dropzone-hint { font-size: 12px; color: $text-secondary; margin: 4px 0 0; }
.file-list { list-style: none; margin: 12px 0 0; padding: 0; }
.file-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 8px 12px;
  border: 1px solid $border-color;
  border-radius: 4px;
  margin-bottom: 6px;
  background: #fff;
}
.file-icon { color: $primary-color; font-size: 20px; }
.file-info { flex: 1; min-width: 0; }
.file-name {
  font-size: 13px;
  color: $text-primary;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
  .file-size { color: $text-secondary; margin-left: 6px; font-size: 12px; }
}
.file-error { color: $danger-color; font-size: 12px; margin-top: 2px; }
</style>
