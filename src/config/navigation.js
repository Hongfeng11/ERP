import { House, Opportunity, Document, SetUp, Timer, ShoppingCart, Box, Wallet, Money, DataAnalysis, View, Key } from '@element-plus/icons-vue'

export const navigation = [
  { title: '经营概览', path: '/overview', icon: House, perm: 'overview:read' },
  { title: '商机管理', path: '/opportunities', icon: Opportunity, perm: 'opportunity:read' },
  { title: '合同管理', path: '/contracts', icon: Document, perm: 'contract:read' },
  { title: '项目管理', path: '/projects', icon: SetUp, perm: 'project:read' },
  { title: '工时管理', path: '/timesheets', icon: Timer, perm: 'timesheet:read' },
  { title: '采购管理', path: '/procurement', icon: ShoppingCart, perm: 'purchase:read' },
  { title: '库存管理', path: '/inventory', icon: Box, perm: 'inventory:read' },
  { title: '财务管理', path: '/finance', icon: Wallet, perm: 'finance:read' },
  { title: '费用管理', path: '/expenses', icon: Money, perm: 'expense:read' },
  { title: '经营报表', path: '/reports', icon: DataAnalysis, perm: 'report:read' },
  { title: '审计日志', path: '/audit', icon: View, perm: 'audit:read' },
  { title: '权限矩阵', path: '/permissions', icon: Key, perm: 'permission:read' },
]
