<script setup lang="ts">
import { onMounted, ref, shallowRef } from 'vue'
import { useRouter } from 'vue-router'
import {
  ElCard,
  ElRow,
  ElCol,
  ElStatistic,
  ElIcon,
  ElButton,
  ElTable,
  ElTableColumn,
  ElTag,
  ElSkeleton,
} from 'element-plus'
import { ChatDotRound, Avatar, Share, Files, ArrowRight } from '@element-plus/icons-vue'
import VChart from 'vue-echarts'
import { use } from 'echarts/core'
import { CanvasRenderer } from 'echarts/renderers'
import { LineChart, PieChart, BarChart } from 'echarts/charts'
import {
  GridComponent,
  TooltipComponent,
  TitleComponent,
  LegendComponent,
} from 'echarts/components'
import { agentApi, type Agent } from '@/api/agent'
import { conversationApi, type Conversation } from '@/api/conversation'

use([
  CanvasRenderer,
  LineChart,
  PieChart,
  BarChart,
  GridComponent,
  TooltipComponent,
  TitleComponent,
  LegendComponent,
])

const router = useRouter()

const loading = ref(true)
const stats = ref({
  agents: 0,
  conversations: 0,
  workflows: 0,
  knowledgeDocs: 0,
})

const recentAgents = ref<Agent[]>([])
const recentConversations = ref<Conversation[]>([])

const trendChart = shallowRef({
  title: { text: '近 7 日对话趋势', left: 'left', textStyle: { fontSize: 14 } },
  tooltip: { trigger: 'axis' },
  xAxis: {
    type: 'category',
    data: Array.from({ length: 7 }, (_, i) => {
      const d = new Date()
      d.setDate(d.getDate() - (6 - i))
      return `${d.getMonth() + 1}/${d.getDate()}`
    }),
  },
  yAxis: { type: 'value' },
  grid: { left: 40, right: 20, top: 40, bottom: 30 },
  series: [
    {
      name: '对话数',
      type: 'line',
      smooth: true,
      areaStyle: { opacity: 0.2 },
      data: [12, 28, 35, 42, 56, 71, 88],
      itemStyle: { color: '#409eff' },
    },
  ],
})

const pieChart = shallowRef({
  tooltip: { trigger: 'item' },
  legend: { bottom: 0 },
  series: [
    {
      type: 'pie',
      radius: ['45%', '70%'],
      avoidLabelOverlap: false,
      label: { show: false },
      data: [
        { value: 1048, name: '客服' },
        { value: 735, name: '知识问答' },
        { value: 580, name: '代码助手' },
        { value: 484, name: '内容生成' },
        { value: 300, name: '其他' },
      ],
    },
  ],
})

onMounted(async () => {
  loading.value = true
  try {
    const [agentRes, convRes] = await Promise.all([
      agentApi.list({ page: 1, size: 5 }),
      conversationApi.list({ page: 1, size: 5 }),
    ])
    recentAgents.value = agentRes.list
    recentConversations.value = convRes.list
    stats.value = {
      agents: agentRes.total,
      conversations: convRes.total,
      workflows: 12,
      knowledgeDocs: 86,
    }
  } catch (err) {
    console.warn('[dashboard] load failed, using demo data', err)
  } finally {
    loading.value = false
  }
})

function goto(path: string) {
  router.push(path)
}
</script>

<template>
  <div class="page-container dashboard">
    <h2 class="page-title">工作台</h2>
    <p class="page-subtitle">欢迎回来,这里是您的智能体运营概览</p>

    <ElSkeleton v-if="loading" :rows="6" animated />

    <template v-else>
      <ElRow :gutter="16" class="stat-row">
        <ElCol :xs="12" :sm="12" :md="6">
          <ElCard shadow="hover" class="stat-card" @click="goto('/agents')">
            <ElStatistic title="智能体" :value="stats.agents">
              <template #suffix>
                <ElIcon class="stat-icon"><Avatar /></ElIcon>
              </template>
            </ElStatistic>
          </ElCard>
        </ElCol>
        <ElCol :xs="12" :sm="12" :md="6">
          <ElCard shadow="hover" class="stat-card" @click="goto('/conversations')">
            <ElStatistic title="对话总数" :value="stats.conversations">
              <template #suffix>
                <ElIcon class="stat-icon"><ChatDotRound /></ElIcon>
              </template>
            </ElStatistic>
          </ElCard>
        </ElCol>
        <ElCol :xs="12" :sm="12" :md="6">
          <ElCard shadow="hover" class="stat-card" @click="goto('/workflows')">
            <ElStatistic title="工作流" :value="stats.workflows">
              <template #suffix>
                <ElIcon class="stat-icon"><Share /></ElIcon>
              </template>
            </ElStatistic>
          </ElCard>
        </ElCol>
        <ElCol :xs="12" :sm="12" :md="6">
          <ElCard shadow="hover" class="stat-card" @click="goto('/knowledge')">
            <ElStatistic title="知识库文档" :value="stats.knowledgeDocs">
              <template #suffix>
                <ElIcon class="stat-icon"><Files /></ElIcon>
              </template>
            </ElStatistic>
          </ElCard>
        </ElCol>
      </ElRow>

      <ElRow :gutter="16" class="chart-row">
        <ElCol :xs="24" :md="16">
          <ElCard shadow="never">
            <template #header>
              <div class="card-title">对话趋势</div>
            </template>
            <VChart :option="trendChart" autoresize style="height: 280px" />
          </ElCard>
        </ElCol>
        <ElCol :xs="24" :md="8">
          <ElCard shadow="never">
            <template #header>
              <div class="card-title">智能体分布</div>
            </template>
            <VChart :option="pieChart" autoresize style="height: 280px" />
          </ElCard>
        </ElCol>
      </ElRow>

      <ElRow :gutter="16" class="list-row">
        <ElCol :xs="24" :md="12">
          <ElCard shadow="never">
            <template #header>
              <div class="flex-between">
                <span class="card-title">最近智能体</span>
                <ElButton text type="primary" @click="goto('/agents')">
                  查看全部 <ElIcon><ArrowRight /></ElIcon>
                </ElButton>
              </div>
            </template>
            <ElTable :data="recentAgents" stripe size="small">
              <ElTableColumn prop="name" label="名称" />
              <ElTableColumn label="状态" width="100">
                <template #default="{ row }">
                  <ElTag :type="(row as Agent).status === 'published' ? 'success' : 'info'" size="small">
                    {{ (row as Agent).status === 'published' ? '已发布' : '草稿' }}
                  </ElTag>
                </template>
              </ElTableColumn>
              <ElTableColumn prop="updatedAt" label="更新时间" width="180" />
            </ElTable>
          </ElCard>
        </ElCol>
        <ElCol :xs="24" :md="12">
          <ElCard shadow="never">
            <template #header>
              <div class="flex-between">
                <span class="card-title">最近对话</span>
                <ElButton text type="primary" @click="goto('/conversations')">
                  查看全部 <ElIcon><ArrowRight /></ElIcon>
                </ElButton>
              </div>
            </template>
            <ElTable :data="recentConversations" stripe size="small">
              <ElTableColumn prop="title" label="标题" />
              <ElTableColumn prop="messageCount" label="消息数" width="80" />
              <ElTableColumn prop="updatedAt" label="更新时间" width="180" />
            </ElTable>
          </ElCard>
        </ElCol>
      </ElRow>
    </template>
  </div>
</template>

<style scoped lang="scss">
.dashboard {
  .page-title {
    font-size: 22px;
    font-weight: 600;
    margin: 0;
  }
  .page-subtitle {
    color: $text-secondary;
    margin: 4px 0 16px;
  }
  .stat-row {
    margin-bottom: 16px;
  }
  .stat-card {
    cursor: pointer;
    transition: transform 0.2s;
    &:hover {
      transform: translateY(-2px);
    }
    :deep(.stat-icon) {
      color: $primary-color;
      font-size: 20px;
    }
  }
  .chart-row,
  .list-row {
    margin-bottom: 16px;
  }
}
</style>
