/** Business invariants are checked before submitting mutations; the backend must enforce them too. */
export function validateInvoiceAmount(amount, contractTotal, alreadyInvoiced = 0) {
  if (![amount, contractTotal, alreadyInvoiced].every(Number.isFinite) || amount <= 0) throw new Error('开票金额必须大于 0')
  if (alreadyInvoiced + amount > contractTotal) throw new Error('累计开票金额不能超过合同总额')
  return true
}
export function validateOutboundQuantity(quantity, availableStock) {
  if (!Number.isFinite(quantity) || quantity <= 0) throw new Error('出库数量必须大于 0')
  if (quantity > availableStock) throw new Error('出库数量不能超过当前可用库存')
  return true
}
export function validateApprovalOwner(approverId, applicantId) {
  if (approverId && applicantId && String(approverId) === String(applicantId)) throw new Error('不能审批自己提交的单据')
  return true
}
