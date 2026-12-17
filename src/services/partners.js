import http from './http'

export const partnersApi = { list: () => http.get('/partners') }
