import http from './http'
export const authApi = {
  async login(credentials) {
    const result = await http.post('/auth/login', credentials)
    if (!result?.token) throw new Error('登录响应缺少 token')
    return result
  },
  me: () => http.get('/auth/me'),
}
