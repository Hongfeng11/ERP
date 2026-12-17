<script setup>
import { computed, onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus, Refresh } from '@element-plus/icons-vue'
import { contractsApi } from '@/services/contracts'
import { partnersApi } from '@/services/partners'
import { useAuthStore } from '@/stores/auth'
import { validateInvoiceAmount } from '@/domain/businessRules'
import { getIdempotencyKey, completeIdempotentOperation } from '@/utils/idempotency'

const auth = useAuthStore()
const contracts = ref([])
const partners = ref([])
const total = ref(0)
const page = ref(1)
const size = ref(20)
const loading = ref(false)
const partnersLoading = ref(false)
const saving = ref(false)
const invoiceSaving = ref(false)
const busyIds = reactive(new Set())
const createVisible = ref(false)
const invoiceVisible = ref(false)
const createFormRef = ref()
const createForm = reactive({ name: '', partnerId: null, amount: null, signDate: '' })
const invoiceForm = reactive({ contract: null, amount: null })
const createRules = {
  name: [{ required: true, message: '请输入合同名称', trigger: 'blur' }],
  partnerId: [{ required: true, message: '请选择客商', trigger: 'change' }],
  amount: [{ required: true, message: '请输入合同金额', trigger: 'change' }, { type: 'number', min: 0.01, message: '合同金额必须大于 0', trigger: 'change' }],
  signDate: [{ required: true, message: '请选择签订日期', trigger: 'change' }],
}
const partnerNames = computed(() => new Map(partners.value.map(partner => [String(partner.id), partner.name])))
const statusLabels = { DRAFT: '草稿', PENDING_APPROVAL: '待审批', APPROVED: '已通过', REJECTED: '已驳回' }
const statusTypes = { DRAFT: 'info', PENDING_APPROVAL: 'warning', APPROVED: 'success', REJECTED: 'danger' }
const money = value => value == null ? '—' : `¥ ${Number(value).toLocaleString('zh-CN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`
const partnerName = id => partnerNames.value.get(String(id)) || `客商 #${id}`
const canApprove = row => auth.user?.role === 'ADMIN' && auth.user?.id != null && row.createdBy != null && String(auth.user.id) !== String(row.createdBy)

async function loadContracts() {
  loading.value = true
  try {
    const result = await contractsApi.list(page.value, size.value)
    contracts.value = result.records || []
    total.value = Number(result.total || 0)
  } catch { /* HTTP errors are displayed by the shared interceptor. */ }
  finally { loading.value = false }
}

async function loadPartners() {
  partnersLoading.value = true
  try { partners.value = await partnersApi.list() || [] }
  catch { /* The user can retry when opening the creation dialog. */ }
  finally { partnersLoading.value = false }
}

function changePage(value) { page.value = value; loadContracts() }
function changeSize(value) { size.value = value; page.value = 1; loadContracts() }

function openCreate() {
  Object.assign(createForm, { name: '', partnerId: null, amount: null, signDate: '' })
  createVisible.value = true
  if (!partners.value.length && !partnersLoading.value) loadPartners()
}

async function createContract() {
  if (saving.value) return
  saving.value = true
  try {
    try { await createFormRef.value.validate() } catch { return }
    if (!createForm.name.trim()) { ElMessage.warning('请输入合同名称'); return }
    await contractsApi.create({ name: createForm.name.trim(), partnerId: createForm.partnerId, amount: createForm.amount, signDate: createForm.signDate })
    createVisible.value = false
    ElMessage.success('合同已创建')
    page.value = 1
    await loadContracts()
  } catch { /* HTTP errors are displayed by the shared interceptor. */ }
  finally { saving.value = false }
}

async function submitContract(row) {
  if (busyIds.has(row.id)) return
  const operation = `contract:${row.id}:submit`
  busyIds.add(row.id)
  try {
    await contractsApi.submit(row.id, getIdempotencyKey(operation))
    completeIdempotentOperation(operation)
    ElMessage.success('合同已提交审批')
    await loadContracts()
  } catch { /* Keep the key so a retry represents the same operation. */ }
  finally { busyIds.delete(row.id) }
}

async function approveContract(row, approved) {
  if (busyIds.has(row.id)) return
  const label = approved ? '通过' : '驳回'
  try { await ElMessageBox.confirm(`确认${label}合同“${row.name}”吗？`, '合同审批', { type: 'warning', confirmButtonText: label, cancelButtonText: '取消' }) }
  catch { return }
  if (busyIds.has(row.id)) return
  const operation = `contract:${row.id}:approve:${approved}`
  busyIds.add(row.id)
  try {
    await contractsApi.approve(row.id, { approved }, getIdempotencyKey(operation))
    completeIdempotentOperation(operation)
    ElMessage.success(`合同已${label}`)
    await loadContracts()
  } catch { /* Keep the key so a retry represents the same operation. */ }
  finally { busyIds.delete(row.id) }
}

async function openInvoice(row) {
  if (busyIds.has(row.id)) return
  busyIds.add(row.id)
  try {
    invoiceForm.contract = await contractsApi.get(row.id)
    invoiceForm.amount = null
    invoiceVisible.value = true
  } catch { /* HTTP errors are displayed by the shared interceptor. */ }
  finally { busyIds.delete(row.id) }
}

async function createInvoice() {
  if (invoiceSaving.value || !invoiceForm.contract) return
  try {
    const amount = invoiceForm.amount == null ? NaN : Number(invoiceForm.amount)
    // Compare in cents to avoid binary floating-point rounding at the invoice limit.
    validateInvoiceAmount(Math.round(amount * 100), Math.round(Number(invoiceForm.contract.amount) * 100), Math.round(Number(invoiceForm.contract.invoicedAmount ?? 0) * 100))
  } catch (error) { ElMessage.warning(error.message); return }
  invoiceSaving.value = true
  try {
    await contractsApi.invoice(invoiceForm.contract.id, { amount: invoiceForm.amount })
    invoiceVisible.value = false
    ElMessage.success('开票成功')
    await loadContracts()
  } catch { /* HTTP errors are displayed by the shared interceptor. */ }
  finally { invoiceSaving.value = false }
}

onMounted(() => { loadContracts(); loadPartners() })
</script>

<template>
  <div class="page-heading">
    <div><div class="eyebrow purple">BUSINESS WORKSPACE</div><h1>合同管理</h1><p>查看和管理合同、审批及开票记录。</p></div>
    <div class="heading-actions"><el-button :icon="Refresh" :loading="loading" @click="loadContracts">刷新</el-button><el-button type="primary" :icon="Plus" @click="openCreate">新建合同</el-button></div>
  </div>
  <section class="panel records-panel">
    <div class="records-toolbar"><div><h3>合同列表</h3><p>共 {{ total }} 条合同</p></div></div>
    <el-table v-loading="loading" :data="contracts" stripe style="width:100%">
      <el-table-column prop="contractNo" label="合同编号" min-width="140" />
      <el-table-column prop="name" label="合同名称" min-width="180" show-overflow-tooltip />
      <el-table-column label="客商" min-width="160" show-overflow-tooltip><template #default="{ row }">{{ partnerName(row.partnerId) }}</template></el-table-column>
      <el-table-column label="合同金额" min-width="130"><template #default="{ row }">{{ money(row.amount) }}</template></el-table-column>
      <el-table-column label="已开票金额" min-width="130"><template #default="{ row }">{{ money(row.invoicedAmount) }}</template></el-table-column>
      <el-table-column label="状态" width="110"><template #default="{ row }"><el-tag :type="statusTypes[row.status] || 'info'" effect="light" round>{{ statusLabels[row.status] || row.status }}</el-tag></template></el-table-column>
      <el-table-column prop="signDate" label="签订日期" width="115" />
      <el-table-column label="操作" min-width="160" fixed="right"><template #default="{ row }">
        <el-button v-if="row.status === 'DRAFT'" link type="primary" :loading="busyIds.has(row.id)" @click="submitContract(row)">提交</el-button>
        <template v-if="row.status === 'PENDING_APPROVAL' && canApprove(row)"><el-button link type="primary" :disabled="busyIds.has(row.id)" @click="approveContract(row, true)">通过</el-button><el-button link type="danger" :disabled="busyIds.has(row.id)" @click="approveContract(row, false)">驳回</el-button></template>
        <el-button v-if="row.status === 'APPROVED'" link type="primary" :loading="busyIds.has(row.id)" @click="openInvoice(row)">开票</el-button>
      </template></el-table-column>
      <template #empty><el-empty description="暂无合同" /></template>
    </el-table>
    <div class="table-pagination"><span>共 {{ total }} 条记录</span><el-pagination background layout="total, sizes, prev, pager, next" :total="total" :current-page="page" :page-size="size" :page-sizes="[10, 20, 50, 100]" @current-change="changePage" @size-change="changeSize" /></div>
  </section>

  <el-dialog v-model="createVisible" title="新建合同" width="520px" :close-on-click-modal="!saving" :close-on-press-escape="!saving" :show-close="!saving" destroy-on-close>
    <el-form ref="createFormRef" :model="createForm" :rules="createRules" label-position="top" @submit.prevent="createContract">
      <el-form-item label="合同名称" prop="name"><el-input v-model="createForm.name" maxlength="200" placeholder="请输入合同名称" /></el-form-item>
      <el-form-item label="客商" prop="partnerId"><el-select v-model="createForm.partnerId" filterable :loading="partnersLoading" placeholder="请选择客商" style="width:100%"><el-option v-for="partner in partners" :key="partner.id" :label="partner.name" :value="partner.id" /></el-select></el-form-item>
      <el-form-item label="合同金额" prop="amount"><el-input-number v-model="createForm.amount" :min="0.01" :precision="2" :step="1000" controls-position="right" style="width:100%" /></el-form-item>
      <el-form-item label="签订日期" prop="signDate"><el-date-picker v-model="createForm.signDate" type="date" value-format="YYYY-MM-DD" placeholder="请选择签订日期" style="width:100%" /></el-form-item>
    </el-form>
    <template #footer><el-button :disabled="saving" @click="createVisible = false">取消</el-button><el-button type="primary" :loading="saving" @click="createContract">创建合同</el-button></template>
  </el-dialog>

  <el-dialog v-model="invoiceVisible" title="合同开票" width="480px" :close-on-click-modal="!invoiceSaving" :close-on-press-escape="!invoiceSaving" :show-close="!invoiceSaving" destroy-on-close>
    <template v-if="invoiceForm.contract"><p>合同：{{ invoiceForm.contract.name }}</p><p>合同金额：{{ money(invoiceForm.contract.amount) }}　已开票：{{ money(invoiceForm.contract.invoicedAmount) }}</p><el-form label-position="top"><el-form-item label="本次开票金额"><el-input-number v-model="invoiceForm.amount" :min="0.01" :precision="2" :step="1000" controls-position="right" style="width:100%" /></el-form-item></el-form></template>
    <template #footer><el-button :disabled="invoiceSaving" @click="invoiceVisible = false">取消</el-button><el-button type="primary" :loading="invoiceSaving" @click="createInvoice">确认开票</el-button></template>
  </el-dialog>
</template>
