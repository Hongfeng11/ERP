-- Run after migrations. Each query returns violating rows; a clean database returns 0 rows per query.

-- 1. Ledger-derived stock must not be negative by item and warehouse.
SELECT i.id AS item_id,i.sku,i.item_name,m.warehouse_code,SUM(m.quantity_delta) AS calculated_on_hand
FROM stock_moves m JOIN items i ON i.id=m.item_id
WHERE m.deleted=0 AND i.deleted=0
GROUP BY i.id,i.sku,i.item_name,m.warehouse_code
HAVING SUM(m.quantity_delta)<0;

-- 2. Cumulative issued invoice amount must not exceed the contract value derived from lines.
SELECT c.id AS contract_id,c.contract_no,COALESCE(lines.contract_total,0) AS contract_total,COALESCE(inv.invoiced_total,0) AS invoiced_total
FROM contracts c
LEFT JOIN (SELECT contract_id,SUM(quantity*unit_price) contract_total FROM contract_lines WHERE deleted=0 GROUP BY contract_id) lines ON lines.contract_id=c.id
LEFT JOIN (SELECT contract_id,SUM(amount) invoiced_total FROM invoices WHERE deleted=0 AND invoice_status='ISSUED' GROUP BY contract_id) inv ON inv.contract_id=c.id
WHERE c.deleted=0 AND COALESCE(inv.invoiced_total,0)>COALESCE(lines.contract_total,0);

-- 3. Receipt allocations against an invoice must not exceed the invoice, and no allocation may use a payment-out record.
SELECT i.id AS invoice_id,i.invoice_no,i.amount,
       SUM(CASE WHEN p.payment_direction='RECEIPT' AND p.payment_status='POSTED' THEN a.allocated_amount ELSE 0 END) AS receipt_allocated_total,
       SUM(CASE WHEN p.payment_direction<>'RECEIPT' OR p.payment_status<>'POSTED' THEN 1 ELSE 0 END) AS invalid_allocation_count
FROM invoices i JOIN payment_allocations a ON a.invoice_id=i.id AND a.deleted=0
JOIN payments p ON p.id=a.payment_id AND p.deleted=0
WHERE i.deleted=0 AND i.invoice_status='ISSUED'
GROUP BY i.id,i.invoice_no,i.amount
HAVING receipt_allocated_total>i.amount OR invalid_allocation_count>0;

-- 4. Allocations from a receipt must not exceed the receipt amount.
SELECT p.id AS payment_id,p.payment_no,p.amount,SUM(a.allocated_amount) AS allocated_total
FROM payments p JOIN payment_allocations a ON a.payment_id=p.id AND a.deleted=0
WHERE p.deleted=0 AND p.payment_status='POSTED'
GROUP BY p.id,p.payment_no,p.amount HAVING SUM(a.allocated_amount)>p.amount;

-- 5. Stock received against a purchase-order line must not exceed its ordered quantity.
SELECT pol.id AS purchase_order_line_id,po.po_no,pol.ordered_quantity,SUM(sm.quantity_delta) AS received_quantity
FROM purchase_order_lines pol JOIN purchase_orders po ON po.id=pol.purchase_order_id AND po.deleted=0
JOIN stock_moves sm ON sm.source_type='PO_LINE' AND sm.source_line_id=pol.id AND sm.movement_type='RECEIPT' AND sm.deleted=0
WHERE pol.deleted=0 GROUP BY pol.id,po.po_no,pol.ordered_quantity HAVING SUM(sm.quantity_delta)>pol.ordered_quantity;

-- 6. Separation of duties: a contract, expense, timesheet or PO approver may not be its creator.
SELECT 'CONTRACT' AS entity_type,id AS entity_id,created_by,approved_by FROM contracts WHERE deleted=0 AND approved_by=created_by
UNION ALL SELECT 'EXPENSE',id,created_by,approved_by FROM expenses WHERE deleted=0 AND approved_by=created_by
UNION ALL SELECT 'TIMESHEET',id,created_by,approved_by FROM timesheets WHERE deleted=0 AND approved_by=created_by
UNION ALL SELECT 'PURCHASE_ORDER',id,created_by,approved_by FROM purchase_orders WHERE deleted=0 AND approved_by=created_by;

-- 7. Only approved contracts may have issued invoices.
SELECT i.id AS invoice_id,i.invoice_no,c.contract_no,c.contract_status
FROM invoices i JOIN contracts c ON c.id=i.contract_id
WHERE i.deleted=0 AND i.invoice_status='ISSUED' AND c.deleted=0 AND c.contract_status<>'APPROVED';
