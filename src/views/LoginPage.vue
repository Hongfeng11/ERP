<script setup>
import { reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { useAuthStore } from '@/stores/auth'
const form = reactive({ username: '', password: '' }), loading = ref(false), auth = useAuthStore(), route = useRoute(), router = useRouter()
async function submit() {
  if (!form.username || !form.password) return ElMessage.warning('请输入账号和密码')
  loading.value = true
  try { await auth.login(form); ElMessage.success('登录成功'); router.replace(String(route.query.redirect || '/overview')) }
  catch (error) { if (!error.messageShown) ElMessage.error(error.response?.data?.message || error.message || '登录失败') }
  finally { loading.value = false }
}
</script>
<template><div class="login-page"><div class="login-art"><div class="login-brand"><div class="brand-mark">Y</div><b>云序 ERP</b></div><div class="art-copy"><span class="eyebrow">ONE PLATFORM · TOTAL CONTROL</span><h1>让经营决策<br>清晰而从容。</h1><p>从商机到财务，连接每一份业务数据。<br>与团队一起，把复杂经营变简单。</p><div class="art-orbit"><div class="orbit-ring ring-one"></div><div class="orbit-ring ring-two"></div><div class="orbit-core">Y</div><div class="orbit-chip chip-a">↗　业务增长</div><div class="orbit-chip chip-b">✦　实时协同</div></div></div><div class="art-footer">© 2026 云序科技　·　让企业管理更简单</div></div><div class="login-panel"><div class="login-box"><span class="eyebrow purple">欢迎回来</span><h2>登录你的工作空间</h2><p class="muted">输入企业账号，继续管理你的业务。</p><el-form @submit.prevent="submit" label-position="top" class="login-form"><el-form-item label="企业账号"><el-input v-model="form.username" size="large" placeholder="请输入账号" autocomplete="username" /></el-form-item><el-form-item label="登录密码"><el-input v-model="form.password" size="large" type="password" placeholder="请输入密码" show-password autocomplete="current-password" @keyup.enter="submit" /></el-form-item><div class="login-meta"><el-checkbox>记住我</el-checkbox><a href="#" @click.prevent="ElMessage.info('请联系企业管理员重置密码')">忘记密码？</a></div><el-button type="primary" size="large" class="login-submit" :loading="loading" @click="submit">登 录</el-button></el-form><div class="login-tip">🔒　你的数据受到企业级安全保护</div></div></div></div></template>
