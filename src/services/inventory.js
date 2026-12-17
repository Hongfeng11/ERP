import http from './http'

export const inventoryApi = {
  list: () => http.get('/inventory'),
  outbound: (id, quantity) => http.post(`/inventory/${id}/outbound`, { quantity }),
}
