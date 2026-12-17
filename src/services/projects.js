import http from './http'

export const projectsApi = {
  list: (page = 1, size = 20) => http.get('/projects', { params: { page, size } }),
}
