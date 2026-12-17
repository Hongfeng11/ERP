<script setup>
import { onMounted, reactive, ref } from 'vue'
import { ElMessage } from 'element-plus'
import { Refresh } from '@element-plus/icons-vue'
import { inventoryApi } from '@/services/inventory'
import { validateOutboundQuantity } from '@/domain/businessRules'

const inventory = ref([])
const loading = ref(false)
const saving = ref(false)
const showOutbound = ref(false)
const form = reactive({ item: null, quantity: null })

async function loadInventory() {
  loading.value = true
  try { inventory.value = await inventoryApi.list() || [] }
  catch { /* The shared request interceptor displays the error. */ }
  finally { loading.value = false }
}

function openOutbound(item) {
  form.item = item
  form.quantity = null
  showOutbound.value = true
}

async function submitOutbound() {
  if (saving.value || !form.item) return
  try {
    const quantity = form.quantity == null ? NaN : Number(form.quantity)
    validateOutboundQuantity(quantity, Number(form.item.quantity))
  } catch (error) { ElMessage.warning(error.message); return }
  saving.value = true
  try {
    await inventoryApi.outbound(form.item.id, form.quantity)
    showOutbound.value = false
    ElMessage.success('出库成功')
    await loadInventory()
  } catch { /* The shared request interceptor displays the error. */ }
  finally { saving.value = false }
}

onMounted(loadInventory)
</script>

<template>
  <div class="page-heading"><div><div class="eyebrow purple">BUSINESS WORKSPACE</div><h1>库存管理</h1><p>查看库存并办理出库。</p></div><div class="heading-actions"><el-button :icon="Refresh" :loading="loading" @click="loadInventory">刷新</el-button></div></div>
  <section class="panel records-panel">
    <div class="records-toolbar"><div><h3>库存列表</h3><p>共 {{ inventory.length }} 条记录</p></div></div>
    <el-table v-loading="loading" :data="inventory" stripe style="width:100%">
      <el-table-column prop="sku" label="SKU" min-width="140" />
      <el-table-column prop="name" label="名称" min-width="200" show-overflow-tooltip />
      <el-table-column prop="quantity" label="数量" min-width="120" />
      <el-table-column prop="warehouse" label="仓库" min-width="150" />
      <el-table-column label="操作" width="100"><template #default="{ row }"><el-button link type="primary" @click="openOutbound(row)">出库</el-button></template></el-table-column>
      <template #empty><el-empty description="暂无库存记录" /></template>
    </el-table>
  </section>
  <el-dialog v-model="showOutbound" title="库存出库" width="480px" :close-on-click-modal="!saving" :close-on-press-escape="!saving" :show-close="!saving" destroy-on-close>
    <template v-if="form.item"><p>物料：{{ form.item.name }}（{{ form.item.sku }}）</p><p>仓库：{{ form.item.warehouse }}　可用数量：{{ form.item.quantity }}</p><el-form label-position="top" @submit.prevent="submitOutbound"><el-form-item label="出库数量"><el-input-number v-model="form.quantity" :min="0.01" :precision="2" controls-position="right" style="width:100%" /></el-form-item></el-form></template>
    <template #footer><el-button :disabled="saving" @click="showOutbound = false">取消</el-button><el-button type="primary" :loading="saving" @click="submitOutbound">确认出库</el-button></template>
  </el-dialog>
</template>
