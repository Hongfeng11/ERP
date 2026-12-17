import axios from 'axios'
import { ElMessage } from 'element-plus'

const http = axios.create({ baseURL: import.meta.env.VITE_API_BASE_URL || '/api/v1', timeout: 15000, headers: { 'Content-Type': 'application/json' } })
http.interceptors.request.use(config => {
  const token = localStorage.getItem('erp_token')
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})
http.interceptors.response.use(response => {
  const body = response.data
  if (body && typeof body.code === 'number') {
    if (body.code !== 0) { ElMessage.error(body.message || '请求失败'); return Promise.reject(Object.assign(new Error(body.message || '请求失败'), { code: body.code, response })) }
    return body.data
  }
  return body
}, error => {
  const status = error.response?.status
  const message = error.response?.data?.message || (status === 500 && !error.response?.data ? '无法连接后端服务，请检查后端是否启动' : error.message || '网络请求失败')
  if (status === 401) {
    localStorage.removeItem('erp_token'); localStorage.removeItem('erp_user')
    if (location.pathname !== '/login') location.assign(`/login?redirect=${encodeURIComponent(location.pathname + location.search)}`)
    else ElMessage.error(message)
  } else if (status === 403 || status === 409) ElMessage.error(message)
  else if (!status) ElMessage.error(message)
  else ElMessage.error(message)
  error.messageShown = true
  return Promise.reject(error)
})
export default http
