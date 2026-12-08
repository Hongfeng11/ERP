-- View 1: contract value is calculated from detail rows; issued invoices are summed from source documents.
CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER VIEW v_contract_billing_reconciliation AS
SELECT c.id AS contract_id, c.contract_no, c.contract_name, c.contract_status, c.party_id,
       COALESCE(cl.contract_total,0.00) AS contract_total,
       COALESCE(inv.invoiced_total,0.00) AS invoiced_total,
       GREATEST(COALESCE(cl.contract_total,0.00)-COALESCE(inv.invoiced_total,0.00),0.00) AS uninvoiced_balance
FROM contracts c
LEFT JOIN (
  SELECT contract_id, SUM(quantity*unit_price) AS contract_total
  FROM contract_lines WHERE deleted=0 GROUP BY contract_id
) cl ON cl.contract_id=c.id
LEFT JOIN (
  SELECT contract_id, SUM(amount) AS invoiced_total
  FROM invoices WHERE deleted=0 AND invoice_status='ISSUED' GROUP BY contract_id
) inv ON inv.contract_id=c.id
WHERE c.deleted=0;

-- View 2: project actual effort/cost is derived from approved timesheets and expenses.
CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER VIEW v_project_delivery_summary AS
SELECT p.id AS project_id, p.project_no, p.project_name, p.project_status, p.approved_budget,
       COALESCE(ts.approved_hours,0.00) AS approved_hours,
       COALESCE(ts.labor_cost,0.00) AS labor_cost,
       COALESCE(ex.approved_expenses,0.00) AS approved_expenses,
       COALESCE(ts.labor_cost,0.00)+COALESCE(ex.approved_expenses,0.00) AS tracked_cost
FROM projects p
LEFT JOIN (
  SELECT project_id, SUM(hours) AS approved_hours, SUM(hours*hourly_rate) AS labor_cost
  FROM timesheets WHERE deleted=0 AND approval_status='APPROVED' GROUP BY project_id
) ts ON ts.project_id=p.id
LEFT JOIN (
  SELECT project_id, SUM(amount) AS approved_expenses
  FROM expenses WHERE deleted=0 AND expense_status IN('APPROVED','PAID') AND project_id IS NOT NULL GROUP BY project_id
) ex ON ex.project_id=p.id
WHERE p.deleted=0;

-- View 3: open receivables and aging buckets; allocations count only posted receipts.
CREATE OR REPLACE ALGORITHM=UNDEFINED SQL SECURITY INVOKER VIEW v_invoice_ar_aging AS
SELECT i.id AS invoice_id, i.invoice_no, i.contract_id, c.contract_no, c.party_id,
       i.invoice_date, i.due_date, i.amount AS invoice_amount,
       COALESCE(a.allocated_total,0.00) AS allocated_total,
       GREATEST(i.amount-COALESCE(a.allocated_total,0.00),0.00) AS outstanding_amount,
       CASE WHEN i.due_date IS NULL OR i.due_date>=CURRENT_DATE THEN 0 ELSE DATEDIFF(CURRENT_DATE,i.due_date) END AS overdue_days,
       CASE WHEN i.due_date IS NULL OR i.due_date>=CURRENT_DATE THEN 'NOT_DUE'
            WHEN DATEDIFF(CURRENT_DATE,i.due_date)<=30 THEN '1_30_DAYS'
            WHEN DATEDIFF(CURRENT_DATE,i.due_date)<=60 THEN '31_60_DAYS'
            WHEN DATEDIFF(CURRENT_DATE,i.due_date)<=90 THEN '61_90_DAYS'
            ELSE 'OVER_90_DAYS' END AS aging_bucket
FROM invoices i
JOIN contracts c ON c.id=i.contract_id AND c.deleted=0
LEFT JOIN (
  SELECT pa.invoice_id, SUM(pa.allocated_amount) AS allocated_total
  FROM payment_allocations pa JOIN payments p ON p.id=pa.payment_id AND p.payment_status='POSTED' AND p.deleted=0
  WHERE pa.deleted=0 GROUP BY pa.invoice_id
) a ON a.invoice_id=i.id
WHERE i.deleted=0 AND i.invoice_status='ISSUED';
