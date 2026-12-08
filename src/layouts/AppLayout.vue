<script setup>
import { computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { Bell, Search, ArrowDown, Plus } from '@element-plus/icons-vue'
import { navigation } from '@/config/navigation'
import { useAuthStore } from '@/stores/auth'

const route = useRoute(), router = useRouter(), auth = useAuthStore()
const menu = computed(() => navigation.filter(item => auth.can(item.perm)))
const pageTitle = computed(() => route.meta.title || '经营概览')
function signOut() { auth.logout(); router.replace('/login') }
</script>
<template>
  <div class="app-shell">
    <aside class="sidebar">
      <div class="brand"><div class="brand-mark">Y</div><div><b>云序 ERP</b><small>ENTERPRISE SUITE</small></div></div>
      <div class="workspace-label">工作空间</div>
      <el-menu :default-active="route.path" router class="side-menu" background-color="transparent" text-color="#a5adc0" active-text-color="#fff">
        <el-menu-item v-for="item in menu" :key="item.path" :index="item.path"><el-icon><component :is="item.icon" /></el-icon><span>{{ item.title }}</span><span v-if="item.path === '/overview'" class="menu-dot"></span></el-menu-item>
      </el-menu>
      <div class="sidebar-bottom"><div class="help-card"><div class="help-icon">✦</div><b>需要帮助？</b><span>查看使用指南与支持</span><el-button size="small" plain>打开帮助中心 ↗</el-button></div><div class="side-foot">© 2026 云序科技</div></div>
    </aside>
    <main class="main-area">
      <header class="topbar"><div class="breadcrumb">工作空间 <span>/</span> <b>{{ pageTitle }}</b></div><div class="top-actions"><el-button text circle aria-label="搜索"><el-icon><Search /></el-icon></el-button><el-badge is-dot class="notice-badge"><el-button text circle aria-label="通知"><el-icon><Bell /></el-icon></el-button></el-badge><div class="top-divider"></div><el-dropdown><div class="profile"><el-avatar :size="34" style="background:#e0e7ff;color:#4f46e5">{{ (auth.user?.name || '管').slice(0,1) }}</el-avatar><div><b>{{ auth.user?.name || '管理员' }}</b><small>系统管理员</small></div><el-icon><ArrowDown /></el-icon></div><template #dropdown><el-dropdown-menu><el-dropdown-item @click="signOut">退出登录</el-dropdown-item></el-dropdown-menu></template></el-dropdown></div></header>
      <section class="page-content"><router-view /></section>
    </main>
  </div>
</template>
