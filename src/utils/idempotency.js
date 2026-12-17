// Keep a key for each unresolved operation, including network retries.
const pending = new Map()

export function getIdempotencyKey(operation) {
  if (!pending.has(operation)) pending.set(operation, crypto.randomUUID())
  return pending.get(operation)
}

export function completeIdempotentOperation(operation) {
  pending.delete(operation)
}
