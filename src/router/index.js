import { createRouter, createWebHistory } from 'vue-router'
import { navigation } from '@/config/navigation'
import { useAuthStore } from '@/stores/auth'
import AppLayout from '@/layouts/AppLayout.vue'
import LoginPage from '@/views/LoginPage.vue'
import OverviewPage from '@/views/OverviewPage.vue'
import ModulePage from '@/views/ModulePage.vue'
import ContractsPage from '@/views/ContractsPage.vue'
import InventoryPage from '@/views/InventoryPage.vue'
import ProjectsPage from '@/views/ProjectsPage.vue'
import OpportunitiesPage from '@/views/OpportunitiesPage.vue'

const dedicatedPages = { '/overview': OverviewPage, '/contracts': ContractsPage, '/inventory': InventoryPage, '/projects': ProjectsPage, '/opportunities': OpportunitiesPage }

const routes = [
  { path: '/login', name: 'login', component: LoginPage, meta: { public: true, title: '登录' } },
  { path: '/', component: AppLayout, children: navigation.map(item => ({ path: item.path.slice(1), name: item.path.slice(1), component: dedicatedPages[item.path] || ModulePage, props: dedicatedPages[item.path] ? undefined : { moduleKey: item.path.slice(1) }, meta: { title: item.title, perm: item.perm } })) },
  { path: '/:pathMatch(.*)*', redirect: '/overview' },
]
const router = createRouter({ history: createWebHistory(), routes })
router.beforeEach(to => {
  const auth = useAuthStore()
  if (!to.meta.public && !auth.isAuthenticated) return { name: 'login', query: { redirect: to.fullPath } }
  if (to.meta.perm && !auth.can(to.meta.perm)) return { name: 'overview' }
})
export default router
