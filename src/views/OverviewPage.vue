<script setup>
import { computed, onMounted, ref } from 'vue'
import { dashboardApi } from '@/services/dashboard'
import { ElMessage } from 'element-plus'
import { ArrowUp, ArrowRight, Plus, Download, MoreFilled } from '@element-plus/icons-vue'
const range = ref('近 30 天')
const dashboard = ref(null)
const dashboardLoading = ref(false)
const money = value => value == null ? '—' : `¥ ${Number(value).toLocaleString('zh-CN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`
const count = value => value == null ? '—' : Number(value).toLocaleString('zh-CN')
const metrics = computed(() => dashboard.value ? [
  { label: '合同总额', value: money(dashboard.value.contractAmount) },
  { label: '已开票金额', value: money(dashboard.value.invoicedAmount) },
  { label: '合同数', value: count(dashboard.value.contractCount) },
  { label: '项目数', value: count(dashboard.value.projectCount) },
  { label: '员工数', value: count(dashboard.value.employeeCount) },
  { label: '客商数', value: count(dashboard.value.partnerCount) },
] : [])
async function loadDashboard() {
  dashboardLoading.value = true
  try { dashboard.value = await dashboardApi.get() }
  catch { /* The shared request interceptor displays the error. */ }
  finally { dashboardLoading.value = false }
}
onMounted(loadDashboard)
const deals = [{ name:'星河科技数字化平台', client:'星河科技有限公司', amount:'¥ 680,000', stage:'方案沟通', progress:72, color:'#4f46e5' },{ name:'远山集团供应链系统', client:'远山控股集团', amount:'¥ 420,000', stage:'商务谈判', progress:54, color:'#0ea5e9' },{ name:'青禾医疗数据中台', client:'青禾医疗科技', amount:'¥ 285,000', stage:'需求确认', progress:36, color:'#f59e0b' },{ name:'北辰制造协同平台', client:'北辰智能制造', amount:'¥ 198,000', stage:'方案沟通', progress:26, color:'#10b981' }]
const activities = [{ initials:'L', color:'lavender', text:'林晓提交了', strong:'星河科技项目合同', time:'10:42' },{ initials:'W', color:'mint', text:'王晨完成了', strong:'Q3 产品研发工时填报', time:'09:58' },{ initials:'C', color:'peach', text:'陈雨申请了', strong:'差旅费用报销 ¥ 2,680', time:'昨天 17:26' },{ initials:'Z', color:'sky', text:'赵磊更新了', strong:'远山集团商机阶段', time:'昨天 16:10' }]
</script>
<template><div class="page-heading"><div><div class="eyebrow purple">SUNDAY, DECEMBER 6</div><h1>早上好，欢迎回来 👋</h1><p>这是你企业今天的经营概况，祝你工作顺利。</p></div><div class="heading-actions"><el-select v-model="range" style="width:132px"><el-option label="近 7 天" value="近 7 天"/><el-option label="近 30 天" value="近 30 天"/><el-option label="本季度" value="本季度"/></el-select><el-button :icon="Download" @click="ElMessage.info('报表导出已加入任务队列')">导出报表</el-button><el-button type="primary" :icon="Plus" @click="ElMessage.info('请选择需要新建的业务模块')">新建业务</el-button></div></div>
<div v-loading="dashboardLoading" style="min-height:137px"><div v-if="metrics.length" class="metric-grid"><article v-for="m in metrics" :key="m.label" class="metric-card"><div class="metric-top"><span>{{ m.label }}</span></div><div class="metric-value">{{ m.value }}</div><div class="metric-bottom">全部数据</div></article></div><el-empty v-else-if="!dashboardLoading" description="暂无经营汇总数据"><el-button type="primary" @click="loadDashboard">重新加载</el-button></el-empty></div>
<div class="content-grid"><section class="panel pipeline-panel"><div class="panel-heading"><div><h3>重点商机</h3><p>演示数据 · 持续跟进，把握每一个增长机会</p></div><el-button text type="primary" @click="$router.push('/opportunities')">查看全部 <el-icon><ArrowRight/></el-icon></el-button></div><div class="table-wrap"><table class="data-table"><thead><tr><th>商机名称</th><th>预计金额</th><th>当前阶段</th><th>推进进度</th></tr></thead><tbody><tr v-for="deal in deals" :key="deal.name"><td><b>{{deal.name}}</b><small>{{deal.client}}</small></td><td class="amount">{{deal.amount}}</td><td><span class="stage-pill"><i :style="{background:deal.color}"></i>{{deal.stage}}</span></td><td><div class="progress-cell"><el-progress :percentage="deal.progress" :stroke-width="6" :show-text="false" :color="deal.color"/><small>{{deal.progress}}%</small></div></td></tr></tbody></table></div></section>
<section class="panel activity-panel"><div class="panel-heading"><div><h3>最近动态</h3><p>演示数据 · 团队最新业务活动</p></div><el-button text circle><el-icon><MoreFilled/></el-icon></el-button></div><div class="activity-list"><div v-for="a in activities" :key="a.strong" class="activity-item"><div :class="['activity-avatar',a.color]">{{a.initials}}</div><div class="activity-copy"><span>{{a.text}}</span><b>{{a.strong}}</b></div><small>{{a.time}}</small></div></div><el-button class="activity-more" text type="primary" @click="$router.push('/audit')">查看全部动态 <el-icon><ArrowRight/></el-icon></el-button></section></div>
<div class="bottom-grid"><section class="panel insight-panel"><div><h3>本月经营目标</h3><p>演示数据 · 朝着季度目标稳步前进</p></div><div class="target-content"><el-progress type="circle" :percentage="68" :width="92" :stroke-width="8" color="#4f46e5"><template #default="{percentage}"><b>{{percentage}}<small>%</small></b></template></el-progress><div><span class="target-label">合同签约目标</span><strong>¥ 1,240,000 <small>/ ¥ 1,800,000</small></strong><span class="target-foot"><i></i>比上月同期增长 12%</span></div><div class="target-decor">✦</div></div></section><section class="panel tips-panel"><div class="tip-icon">✦</div><div><b>本周经营小贴士（演示）</b><p>有 <strong>3 个商机</strong> 已超过 7 天未更新，建议及时联系跟进，把握成交机会。</p></div><el-button text type="primary" @click="$router.push('/opportunities')">去跟进 <el-icon><ArrowRight/></el-icon></el-button></section></div></template>
