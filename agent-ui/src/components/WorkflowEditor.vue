<script setup lang="ts">
import { onBeforeUnmount, onMounted, ref, shallowRef } from 'vue'
import { ElButton, ElTooltip } from 'element-plus'
import { Delete, ZoomIn, ZoomOut, FullScreen, Refresh, Download } from '@element-plus/icons-vue'
import { Graph } from '@antv/x6'
import type { WorkflowNode, WorkflowEdge } from '@/api/workflow'

type NodeType = WorkflowNode['type']

interface NodeMeta {
  type: NodeType
  label: string
  color: string
  icon: string
}

const NODE_META: Record<NodeType, NodeMeta> = {
  start: { type: 'start', label: '开始', color: '#67c23a', icon: '▶' },
  llm: { type: 'llm', label: 'LLM', color: '#409eff', icon: '🤖' },
  tool: { type: 'tool', label: '工具', color: '#e6a23c', icon: '🔧' },
  condition: { type: 'condition', label: '条件', color: '#f56c6c', icon: '◆' },
  code: { type: 'code', label: '代码', color: '#909399', icon: '⟨⟩' },
  http: { type: 'http', label: 'HTTP', color: '#9c27b0', icon: '⇄' },
  end: { type: 'end', label: '结束', color: '#6c757d', icon: '■' },
}

const containerRef = ref<HTMLElement | null>(null)
const graph = shallowRef<Graph | null>(null)
const selectedNode = ref<WorkflowNode | null>(null)

let nodeIdSeq = 1
function nextId(prefix: string) {
  return `${prefix}-${Date.now()}-${nodeIdSeq++}`
}

function registerNodeShapes() {
  // X6 v2: Graph.registerNode is a static alias for Node.registry.register
  Object.values(NODE_META).forEach((meta) => {
    Graph.registerNode(`wf-${meta.type}`, {
      width: 120,
      height: 48,
      attrs: {
        body: {
          rx: 6, ry: 6,
          fill: meta.color, stroke: meta.color,
          'fill-opacity': 0.1, 'stroke-width': 1.5,
        },
        label: {
          text: `${meta.icon}  ${meta.label}`,
          fill: '#303133',
          'font-size': 13, 'font-weight': 500,
          'text-anchor': 'middle', 'text-valign': 'middle',
        },
      },
      ports: {
        groups: {
          in: {
            position: { name: 'left' },
            attrs: { circle: { r: 4, magnet: true, stroke: '#5f95ff', fill: '#fff' } },
          },
          out: {
            position: { name: 'right' },
            attrs: { circle: { r: 4, magnet: true, stroke: '#5f95ff', fill: '#fff' } },
          },
        },
        items: meta.type === 'end'
          ? [{ group: 'in' }]
          : meta.type === 'start'
          ? [{ group: 'out' }]
          : [{ group: 'in' }, { group: 'out' }],
      },
    })
  })
}

function onMount() {
  if (!containerRef.value) return
  graph.value = new Graph({
    container: containerRef.value,
    background: { color: '#f8fafc' },
    grid: { visible: true, type: 'mesh', size: 12, args: { color: '#e4e7ed' } },
    panning: true,
    mousewheel: { enabled: true, zoomAtMousePosition: true, modifiers: 'ctrl' },
    connecting: {
      router: 'manhattan',
      connector: { name: 'rounded', args: { radius: 6 } },
      snap: { radius: 20 },
      allowBlank: false,
      allowLoop: false,
      allowNode: false,
      allowEdge: false,
      allowMulti: 'withPort',
      highlight: true,
    },
    highlighting: {
      magnetAvailable: { name: 'stroke', args: { padding: 4, attrs: { stroke: '#5f95ff' } } },
    },
  })

  registerNodeShapes()

  graph.value.on('node:click', ({ node }) => {
    selectedNode.value = {
      id: node.id,
      type: (node.getData()?.type as NodeType) || 'llm',
      label: (node.getData()?.label as string) || node.attr('label/text') || node.id,
      x: node.getPosition().x,
      y: node.getPosition().y,
      data: node.getData()?.data,
    }
  })
  graph.value.on('blank:click', () => { selectedNode.value = null })

  addNode('start', 80, 200)
}

function addNode(type: NodeType, x?: number, y?: number) {
  if (!graph.value) return
  const meta = NODE_META[type]
  const id = nextId(type)
  const pos = x !== undefined && y !== undefined
    ? { x, y }
    : { x: 120 + Math.random() * 360, y: 80 + Math.random() * 240 }
  graph.value.addNode({
    id,
    shape: `wf-${type}`,
    x: pos.x,
    y: pos.y,
    label: `${meta.icon}  ${meta.label}`,
    data: { type, label: meta.label },
  })
}

function deleteSelected() {
  if (!graph.value) return
  if (selectedNode.value) {
    const node = graph.value.getCellById(selectedNode.value.id)
    if (node) node.remove()
    selectedNode.value = null
  } else {
    graph.value.clearCells()
  }
}

function clearAll() {
  if (!graph.value) return
  graph.value.clearCells()
  selectedNode.value = null
  addNode('start', 80, 200)
}

function autoLayout() {
  if (!graph.value) return
  const order: NodeType[] = ['start', 'llm', 'tool', 'condition', 'code', 'http', 'end']
  const cells = graph.value.getNodes()
  const cols: Record<NodeType, typeof cells> = { start: [], llm: [], tool: [], condition: [], code: [], http: [], end: [] }
  cells.forEach((n) => {
    const t = (n.getData()?.type as NodeType) || 'llm'
    cols[t].push(n)
  })
  let y = 80
  order.forEach((t) => {
    cols[t].forEach((n, i) => { n.position(80 + i * 180, y) })
    y += 100
  })
}

function zoomIn() { graph.value?.zoom(0.1) }
function zoomOut() { graph.value?.zoom(-0.1) }
function zoomFit() { graph.value?.zoomToFit({ padding: 16, maxScale: 1 }) }

function exportJson() {
  const data = getData()
  const blob = new Blob([JSON.stringify(data, null, 2)], { type: 'application/json' })
  const a = document.createElement('a')
  a.href = URL.createObjectURL(blob)
  a.download = `workflow-${Date.now()}.json`
  a.click()
  URL.revokeObjectURL(a.href)
}

function getData(): { nodes: WorkflowNode[]; edges: WorkflowEdge[] } {
  if (!graph.value) return { nodes: [], edges: [] }
  const nodes: WorkflowNode[] = graph.value.getNodes().map((n) => ({
    id: n.id,
    type: (n.getData()?.type as NodeType) || 'llm',
    label: (n.getData()?.label as string) || '',
    x: n.getPosition().x,
    y: n.getPosition().y,
    data: n.getData()?.data,
  }))
  const edges: WorkflowEdge[] = graph.value.getEdges().map((e) => ({
    id: e.id,
    source: e.getSourceCellId() || '',
    target: e.getTargetCellId() || '',
    sourcePort: e.getSourcePortId() || undefined,
    targetPort: e.getTargetPortId() || undefined,
  }))
  return { nodes, edges }
}

function setData(nodes: WorkflowNode[], edges: WorkflowEdge[]) {
  if (!graph.value) return
  graph.value.clearCells()
  nodes.forEach((n) => {
    addNode(n.type, n.x, n.y)
    const cell = graph.value!.getCellById(n.id) ?? graph.value!.getNodes().slice(-1)[0]
    if (cell && cell.id !== n.id) {
      cell.remove()
      graph.value!.addNode({
        id: n.id,
        shape: `wf-${n.type}`,
        x: n.x, y: n.y,
        label: n.label,
        data: { type: n.type, label: n.label, data: n.data },
      })
    } else if (cell) {
      cell.setData({ type: n.type, label: n.label, data: n.data })
    }
  })
  edges.forEach((e) => {
    if (!e.source || !e.target) return
    graph.value!.addEdge({
      id: e.id,
      source: e.source,
      target: e.target,
      sourcePort: e.sourcePort,
      targetPort: e.targetPort,
      attrs: { line: { stroke: '#5f95ff', strokeWidth: 1.5, targetMarker: { name: 'block', size: 8 } } },
    })
  })
}

defineExpose({ getData, setData, addNode, clearAll })

onMounted(onMount)
onBeforeUnmount(() => {
  graph.value?.dispose()
  graph.value = null
})
</script>

<template>
  <div class="workflow-editor">
    <aside class="wf-sidebar">
      <div class="sidebar-title">节点</div>
      <div class="node-palette">
        <ElTooltip v-for="meta in Object.values(NODE_META)" :key="meta.type"
          :content="meta.label" placement="right">
          <div class="palette-item" :style="{ borderColor: meta.color }" @click="addNode(meta.type)">
            <span class="palette-icon" :style="{ background: meta.color }">{{ meta.icon }}</span>
            <span class="palette-label">{{ meta.label }}</span>
          </div>
        </ElTooltip>
      </div>

      <div class="sidebar-title">操作</div>
      <div class="op-list">
        <ElButton :icon="Refresh" size="small" @click="autoLayout">自动布局</ElButton>
        <ElButton :icon="ZoomIn" size="small" @click="zoomIn">放大</ElButton>
        <ElButton :icon="ZoomOut" size="small" @click="zoomOut">缩小</ElButton>
        <ElButton :icon="FullScreen" size="small" @click="zoomFit">适配</ElButton>
        <ElButton :icon="Download" size="small" @click="exportJson">导出 JSON</ElButton>
        <ElButton :icon="Delete" size="small" type="danger" @click="clearAll">清空</ElButton>
      </div>
    </aside>

    <main ref="containerRef" class="wf-canvas" />

    <aside v-if="selectedNode" class="wf-inspector">
      <div class="sidebar-title">节点属性</div>
      <div class="inspector-body">
        <div class="inspector-row">
          <span class="label">ID</span>
          <span class="value">{{ selectedNode.id }}</span>
        </div>
        <div class="inspector-row">
          <span class="label">类型</span>
          <span class="value">{{ selectedNode.type }}</span>
        </div>
        <div class="inspector-row">
          <span class="label">标签</span>
          <span class="value">{{ selectedNode.label }}</span>
        </div>
        <div class="inspector-row">
          <span class="label">位置</span>
          <span class="value">x: {{ Math.round(selectedNode.x) }}, y: {{ Math.round(selectedNode.y) }}</span>
        </div>
        <ElButton type="danger" size="small" :icon="Delete" @click="deleteSelected">删除节点</ElButton>
      </div>
    </aside>
  </div>
</template>

<style scoped lang="scss">
.workflow-editor {
  display: grid;
  grid-template-columns: 220px 1fr 260px;
  height: 100%;
  background: #fff;
}
.wf-sidebar {
  border-right: 1px solid $border-color;
  padding: 12px;
  background: #fafbfc;
  overflow: auto;
}
.wf-inspector {
  border-left: 1px solid $border-color;
  padding: 12px;
  background: #fafbfc;
  overflow: auto;
}
.sidebar-title {
  font-size: 12px;
  font-weight: 600;
  color: $text-secondary;
  text-transform: uppercase;
  margin: 8px 0;
  letter-spacing: 0.5px;
}
.node-palette {
  display: flex;
  flex-direction: column;
  gap: 6px;
  margin-bottom: 16px;
}
.palette-item {
  display: flex;
  align-items: center;
  gap: 8px;
  padding: 6px 8px;
  background: #fff;
  border: 1px solid;
  border-radius: 4px;
  cursor: grab;
  font-size: 13px;
  user-select: none;
  &:active { cursor: grabbing; }
}
.palette-icon {
  width: 24px;
  height: 24px;
  border-radius: 4px;
  display: flex;
  align-items: center;
  justify-content: center;
  color: #fff;
  font-size: 12px;
}
.palette-label { color: $text-primary; }
.op-list {
  display: flex;
  flex-direction: column;
  gap: 6px;
}
.wf-canvas {
  position: relative;
  overflow: hidden;
  min-height: 0;
}
.inspector-body {
  display: flex;
  flex-direction: column;
  gap: 10px;
}
.inspector-row {
  display: flex;
  justify-content: space-between;
  font-size: 12px;
  .label { color: $text-secondary; }
  .value { color: $text-primary; word-break: break-all; text-align: right; }
}
@media (max-width: 1100px) {
  .workflow-editor {
    grid-template-columns: 200px 1fr;
    .wf-inspector { display: none; }
  }
}
</style>
