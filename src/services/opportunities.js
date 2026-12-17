import http from './http'

export const opportunitiesApi = {
  list: (page = 1, size = 20) => http.get('/opportunities', { params: { page, size } }),
  get: id => http.get(`/opportunities/${id}`),
  create: data => http.post('/opportunities', data),
  changeStage: (id, stage) => http.put(`/opportunities/${id}/stage`, { stage }),
}
