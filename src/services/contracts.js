import http from './http'

export const contractsApi = {
  list: (page = 1, size = 20) => http.get('/contracts', { params: { page, size } }),
  get: id => http.get(`/contracts/${id}`),
  create: data => http.post('/contracts', data),
  submit: (id, key) => http.post(`/contracts/${id}/submit`, null, { headers: { 'Idempotency-Key': key } }),
  approve: (id, data, key) => http.post(`/contracts/${id}/approve`, data, { headers: { 'Idempotency-Key': key } }),
  invoice: (id, data) => http.post(`/contracts/${id}/invoices`, data),
}
