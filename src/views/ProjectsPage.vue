<script setup>
import { onMounted, ref } from 'vue'
import { Refresh } from '@element-plus/icons-vue'
import { projectsApi } from '@/services/projects'

const projects = ref([])
const loading = ref(false)
const page = ref(1)
const size = ref(20)
const total = ref(0)
let lastRequest = 0
const statusLabels = { PLANNING: '规划中', IN_PROGRESS: '进行中', ON_HOLD: '已暂停', COMPLETED: '已完成', CANCELLED: '已取消' }
const statusTypes = { PLANNING: 'info', IN_PROGRESS: 'primary', ON_HOLD: 'warning', COMPLETED: 'success', CANCELLED: 'danger' }
const money = value => value == null ? '—' : `¥ ${Number(value).toLocaleString('zh-CN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`

async function loadProjects() {
  const request = ++lastRequest
  loading.value = true
  try {
    const result = await projectsApi.list(page.value, size.value)
    if (request !== lastRequest) return
    projects.value = result.records || []
    total.value = Number(result.total || 0)
  } catch { /* The shared request interceptor displays the error. */ }
  finally { if (request === lastRequest) loading.value = false }
}
function changePage(value) { page.value = value; loadProjects() }
function changeSize(value) { size.value = value; page.value = 1; loadProjects() }
onMounted(loadProjects)
</script>

<template>
  <div class="page-heading"><div><div class="eyebrow purple">BUSINESS WORKSPACE</div><h1>项目管理</h1><p>查看企业项目与交付状态。</p></div><div class="heading-actions"><el-button :icon="Refresh" :loading="loading" @click="loadProjects">刷新</el-button></div></div>
  <section class="panel records-panel">
    <div class="records-toolbar"><div><h3>项目列表</h3><p>共 {{ total }} 条项目</p></div></div>
    <el-table v-loading="loading" :data="projects" stripe style="width:100%">
      <el-table-column prop="projectNo" label="项目编号" min-width="150" />
      <el-table-column prop="name" label="项目名称" min-width="200" show-overflow-tooltip />
      <el-table-column label="状态" width="120"><template #default="{ row }"><el-tag :type="statusTypes[row.status] || 'info'" effect="light" round>{{ statusLabels[row.status] || row.status }}</el-tag></template></el-table-column>
      <el-table-column label="预算" min-width="140"><template #default="{ row }">{{ money(row.budget) }}</template></el-table-column>
      <el-table-column prop="startDate" label="开始日期" min-width="120" />
      <el-table-column prop="endDate" label="结束日期" min-width="120" />
      <template #empty><el-empty description="暂无项目" /></template>
    </el-table>
    <div class="table-pagination"><span>共 {{ total }} 条记录</span><el-pagination background layout="sizes, prev, pager, next" :total="total" :current-page="page" :page-size="size" :page-sizes="[10, 20, 50, 100]" @current-change="changePage" @size-change="changeSize" /></div>
  </section>
</template>
