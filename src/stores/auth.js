import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import { authApi } from '@/services/auth'

export const useAuthStore = defineStore('auth', () => {
  const token = ref(localStorage.getItem('erp_token') || '')
  const user = ref(JSON.parse(localStorage.getItem('erp_user') || 'null'))
  const permissions = computed(() => user.value?.permissions || [])
  const isAuthenticated = computed(() => Boolean(token.value))
  function setSession(data) {
    token.value = data.token
    user.value = data.user || { name: '管理员', permissions: ['*'] }
    localStorage.setItem('erp_token', token.value)
    localStorage.setItem('erp_user', JSON.stringify(user.value))
  }
  async function login(credentials) { setSession(await authApi.login(credentials)) }
  function logout() {
    token.value = ''; user.value = null
    localStorage.removeItem('erp_token'); localStorage.removeItem('erp_user')
  }
  function can(permission) { return permissions.value.includes('*') || permissions.value.includes(permission) }
  return { token, user, permissions, isAuthenticated, login, logout, can }
})
