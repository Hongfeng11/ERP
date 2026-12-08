import { useAuthStore } from '@/stores/auth'
export const permissionDirective = {
  mounted(el, binding) { if (!useAuthStore().can(binding.value)) el.remove() },
}
