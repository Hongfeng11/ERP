<script setup>
import { computed, ref } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { Plus, Search, Refresh, Download, ArrowRight } from '@element-plus/icons-vue'
import { navigation } from '@/config/navigation'
import { validateInvoiceAmount, validateOutboundQuantity, validateApprovalOwner } from '@/domain/businessRules'
const props = defineProps({ moduleKey: { type: String, required: true } })
const router = useRouter(), keyword = ref(''), filter = ref('全部状态')
const meta = computed(() => navigation.find(item => item.path.slice(1) === props.moduleKey) || navigation[1])
const rows = computed(() => {
  const title = meta.value.title
  if (props.moduleKey === 'opportunities') return [
    ['OPP-2026-0086','星河科技数字化平台','星河科技有限公司','¥ 680,000','方案沟通','林晓','2026-12-06'],['OPP-2026-0085','远山集团供应链系统','远山控股集团','¥ 420,000','商务谈判','赵磊','2026-12-05'],['OPP-2026-0084','青禾医疗数据中台','青禾医疗科技','¥ 285,000','需求确认','陈雨','2026-12-04'],['OPP-2026-0083','北辰制造协同平台','北辰智能制造','¥ 198,000','方案沟通','林晓','2026-12-03'],['OPP-2026-0082','云帆教育管理系统','云帆教育集团','¥ 156,000','初步接洽','王晨','2026-12-02']]
  if (props.moduleKey === 'contracts') return [['CT-2026-0312','星河科技平台实施合同','星河科技有限公司','¥ 680,000','履行中','林晓','2026-12-06'],['CT-2026-0311','远山供应链服务合同','远山控股集团','¥ 420,000','待审批','赵磊','2026-12-05'],['CT-2026-0310','青禾医疗数据服务合同','青禾医疗科技','¥ 285,000','履行中','陈雨','2026-12-04']]
  return [['#2026-0086',`${title}记录 · 星河科技`,`星河科技有限公司`,'¥ 86,000','进行中','林晓','2026-12-06'],['#2026-0085',`${title}申请 · 远山集团`,`远山控股集团`,'¥ 42,000','待审批','赵磊','2026-12-05'],['#2026-0084',`${title}记录 · 青禾医疗`,`青禾医疗科技`,'¥ 28,500','已完成','陈雨','2026-12-04'],['#2026-0083',`${title}申请 · 北辰制造`,`北辰智能制造`,'¥ 19,800','进行中','王晨','2026-12-03']]
})
const filteredRows = computed(() => rows.value.filter(row => row.join(' ').toLowerCase().includes(keyword.value.toLowerCase()) && (filter.value === '全部状态' || row[4] === filter.value)))
const stats = computed(() => props.moduleKey === 'inventory' ? [['库存品类','128'],['库存总值','¥ 1,286,400'],['低库存预警','06'],['待出库','12']] : props.moduleKey === 'finance' || props.moduleKey === 'expenses' ? [['本月总额','¥ 386,200'],['待审批','08'],['已完成','126'],['同比增长','+12.8%']] : [['总记录','128'],['进行中','24'],['待处理','08'],['本月新增','+16']])
function createItem() { ElMessage.success(`已打开新建${meta.value.title}流程（请连接后端创建接口）`) }
function resetFilters() { keyword.value=''; filter.value='全部状态' }
function checkBusinessRule() {
  try {
    if (props.moduleKey === 'contracts' || props.moduleKey === 'finance') validateInvoiceAmount(120000, 680000, 600000)
    else if (props.moduleKey === 'inventory' || props.moduleKey === 'procurement') validateOutboundQuantity(15, 12)
    else validateApprovalOwner('user-001', 'user-001')
    ElMessage.success('业务校验通过')
  } catch (error) { ElMessage.warning(error.message) }
}
</script>
<template><div class="page-heading"><div><div class="eyebrow purple">BUSINESS WORKSPACE</div><h1>{{meta.title}}</h1><p>统一管理企业{{meta.title.replace('管理','')}}数据与业务流程。</p></div><div class="heading-actions"><el-button :icon="Download" @click="ElMessage.info('报表导出已加入任务队列')">导出</el-button><el-button type="primary" :icon="Plus" v-perm="meta.perm" @click="createItem">新建{{meta.title.replace('管理','')}}</el-button></div></div>
<div class="module-stats"><div v-for="s in stats" :key="s[0]" class="panel stat-card"><span>{{s[0]}}</span><b>{{s[1]}}</b><small>较上月 <em>↗ 8.6%</em></small></div></div>
<section class="panel records-panel"><div class="records-toolbar"><div><h3>{{meta.title}}列表</h3><p>查看和管理所有{{meta.title.replace('管理','')}}记录</p></div><div class="toolbar-controls"><el-input v-model="keyword" placeholder="搜索名称、编号..." clearable :prefix-icon="Search" style="width:230px"/><el-select v-model="filter" style="width:130px"><el-option label="全部状态" value="全部状态"/><el-option label="进行中" value="进行中"/><el-option label="待审批" value="待审批"/><el-option label="已完成" value="已完成"/><el-option label="履行中" value="履行中"/></el-select><el-button :icon="Refresh" circle @click="resetFilters"/></div></div><el-table :data="filteredRows" stripe style="width:100%"><el-table-column prop="0" label="编号" width="145"/><el-table-column prop="1" label="名称" min-width="200"><template #default="scope"><b class="table-title">{{scope.row[1]}}</b></template></el-table-column><el-table-column prop="2" label="客户 / 关联方" min-width="160"/><el-table-column prop="3" label="金额" width="130"/><el-table-column prop="4" label="状态" width="120"><template #default="scope"><el-tag :type="scope.row[4]==='待审批'?'warning':scope.row[4]==='已完成'?'success':'primary'" effect="light" round>{{scope.row[4]}}</el-tag></template></el-table-column><el-table-column prop="5" label="负责人" width="100"/><el-table-column prop="6" label="更新时间" width="120"/><el-table-column label="操作" width="100" fixed="right"><template #default><el-button link type="primary" @click="ElMessage.info('详情接口接入后可查看完整记录')">详情 <el-icon><ArrowRight/></el-icon></el-button></template></el-table-column><template #empty><el-empty description="没有匹配的业务记录"/></template></el-table><div class="table-pagination"><span>共 {{filteredRows.length}} 条记录</span><el-pagination background layout="prev, pager, next" :total="filteredRows.length" :page-size="10"/></div></section>
<div class="module-note">提示：页面数据为演示占位，可通过 <code>/api/v1</code> REST 接口接入实时业务数据。<el-button v-if="['contracts','finance','inventory','procurement','expenses'].includes(moduleKey)" link type="primary" @click="checkBusinessRule">试运行{{moduleKey==='contracts'||moduleKey==='finance'?'开票额度':moduleKey==='inventory'||moduleKey==='procurement'?'库存出库':'审批人自审'}}校验</el-button></div></template>
