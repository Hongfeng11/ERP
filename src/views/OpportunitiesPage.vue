<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import { ElMessage } from 'element-plus'
import { Plus, Refresh } from '@element-plus/icons-vue'
import { opportunitiesApi } from '@/services/opportunities'
import { partnersApi } from '@/services/partners'

const stages = [
  { value: 'NEW', label: '新建' }, { value: 'QUALIFYING', label: '需求确认' },
  { value: 'PROPOSAL', label: '方案沟通' }, { value: 'NEGOTIATION', label: '商务谈判' },
  { value: 'WON', label: '已赢单' }, { value: 'LOST', label: '已输单' },
]
const rows = ref([]), partners = ref([]), loading = ref(false), partnersLoading = ref(false)
const saving = ref(false), visible = ref(false), formRef = ref(), busyIds = reactive(new Set())
const page = ref(1), size = ref(20), total = ref(0)
const form = reactive({ name: '', partnerId: null, amount: null, expectedCloseDate: '' })
const partnerNames = computed(() => new Map(partners.value.map(p => [String(p.id), p.name])))
const rules = {
  name: [{ required: true, message: '请输入商机名称', trigger: 'blur' }, { max: 200, message: '最多输入 200 个字符', trigger: 'blur' }],
  partnerId: [{ required: true, message: '请选择客商', trigger: 'change' }],
  amount: [{ required: true, message: '请输入预计金额', trigger: 'change' }, { type: 'number', min: 0.01, message: '金额必须大于 0', trigger: 'change' }],
}
const money = value => value == null ? '—' : `¥ ${Number(value).toLocaleString('zh-CN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`
let lastRequest = 0
async function load() {
  const request = ++lastRequest
  loading.value = true
  try {
    const result = await opportunitiesApi.list(page.value, size.value)
    if (request !== lastRequest) return
    rows.value = result.records || []
    total.value = Number(result.total || 0)
  } catch { /* HTTP errors are displayed by the shared interceptor. */ }
  finally { if (request === lastRequest) loading.value = false }
}
async function loadPartners() {
  partnersLoading.value = true
  try { partners.value = await partnersApi.list() || [] }
  catch { /* HTTP errors are displayed by the shared interceptor. */ }
  finally { partnersLoading.value = false }
}
function changePage(value) { page.value = value; load() }
function changeSize(value) { size.value = value; page.value = 1; load() }
function openCreate() {
  Object.assign(form, { name: '', partnerId: null, amount: null, expectedCloseDate: '' })
  visible.value = true
  if (!partners.value.length && !partnersLoading.value) loadPartners()
}
async function create() {
  if (saving.value) return
  saving.value = true
  try {
    try { await formRef.value.validate() } catch { return }
    if (!form.name.trim()) { ElMessage.warning('请输入商机名称'); return }
    const body = { name: form.name.trim(), partnerId: form.partnerId, amount: form.amount }
    if (form.expectedCloseDate) body.expectedCloseDate = form.expectedCloseDate
    await opportunitiesApi.create(body)
    visible.value = false
    ElMessage.success('商机已创建')
    page.value = 1
    await load()
  } catch { /* HTTP errors are displayed by the shared interceptor. */ }
  finally { saving.value = false }
}
async function updateStage(row, stage) {
  if (stage === row.stage || busyIds.has(row.id)) return
  busyIds.add(row.id)
  try {
    const result = await opportunitiesApi.changeStage(row.id, stage)
    row.stage = result.stage
    ElMessage.success('商机阶段已更新')
    await load()
  } catch { await load() }
  finally { busyIds.delete(row.id) }
}
onMounted(() => { load(); loadPartners() })
</script>

<template>
  <div class="page-heading"><div><div class="eyebrow purple">BUSINESS WORKSPACE</div><h1>商机管理</h1><p>跟进商机与销售阶段。</p></div><div class="heading-actions"><el-button :icon="Refresh" :loading="loading" @click="load">刷新</el-button><el-button type="primary" :icon="Plus" @click="openCreate">新建商机</el-button></div></div>
  <section class="panel records-panel">
    <div class="records-toolbar"><div><h3>商机列表</h3><p>共 {{ total }} 条商机</p></div></div>
    <el-table v-loading="loading" :data="rows" stripe style="width:100%">
      <el-table-column prop="opportunityNo" label="编号" min-width="210" show-overflow-tooltip />
      <el-table-column prop="name" label="名称" min-width="180" show-overflow-tooltip />
      <el-table-column label="客商" min-width="160" show-overflow-tooltip><template #default="{ row }">{{ partnerNames.get(String(row.partnerId)) || `客商 #${row.partnerId}` }}</template></el-table-column>
      <el-table-column label="金额" min-width="130"><template #default="{ row }">{{ money(row.amount) }}</template></el-table-column>
      <el-table-column label="阶段" min-width="145"><template #default="{ row }"><el-select :model-value="row.stage" :disabled="busyIds.has(row.id)" :loading="busyIds.has(row.id)" @change="value => updateStage(row, value)"><el-option v-for="stage in stages" :key="stage.value" :label="stage.label" :value="stage.value" /></el-select></template></el-table-column>
      <el-table-column prop="createdAt" label="创建时间" min-width="170" />
      <template #empty><el-empty description="暂无商机" /></template>
    </el-table>
    <div class="table-pagination"><span>共 {{ total }} 条记录</span><el-pagination background layout="sizes, prev, pager, next" :total="total" :current-page="page" :page-size="size" :page-sizes="[10,20,50,100]" @current-change="changePage" @size-change="changeSize" /></div>
  </section>
  <el-dialog v-model="visible" title="新建商机" width="520px" :close-on-click-modal="!saving" :close-on-press-escape="!saving" :show-close="!saving" destroy-on-close>
    <el-form ref="formRef" :model="form" :rules="rules" label-position="top" @submit.prevent="create">
      <el-form-item label="商机名称" prop="name"><el-input v-model="form.name" maxlength="200" placeholder="请输入商机名称" /></el-form-item>
      <el-form-item label="客商" prop="partnerId"><el-select v-model="form.partnerId" filterable :loading="partnersLoading" placeholder="请选择客商" style="width:100%"><el-option v-for="partner in partners" :key="partner.id" :label="partner.name" :value="partner.id" /></el-select></el-form-item>
      <el-form-item label="预计金额" prop="amount"><el-input-number v-model="form.amount" :min="0.01" :precision="2" :step="1000" controls-position="right" style="width:100%" /></el-form-item>
      <el-form-item label="预计成交日期（选填）"><el-date-picker v-model="form.expectedCloseDate" type="date" value-format="YYYY-MM-DD" placeholder="请选择预计成交日期" style="width:100%" /></el-form-item>
    </el-form>
    <template #footer><el-button :disabled="saving" @click="visible = false">取消</el-button><el-button type="primary" :loading="saving" @click="create">创建商机</el-button></template>
  </el-dialog>
</template>
