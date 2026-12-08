-- ERP operational schema. All monetary values are DECIMAL; stock is an append-only movement ledger.
CREATE TABLE employees (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '员工主键',
  employee_no VARCHAR(32) NOT NULL COMMENT '员工编号',
  full_name VARCHAR(100) NOT NULL COMMENT '姓名',
  department VARCHAR(100) NULL COMMENT '部门',
  job_title VARCHAR(100) NULL COMMENT '岗位',
  email VARCHAR(190) NULL COMMENT '邮箱',
  phone VARCHAR(32) NULL COMMENT '电话',
  employment_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE' COMMENT 'ACTIVE/INACTIVE/TERMINATED',
  hired_on DATE NULL COMMENT '入职日期',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  created_by BIGINT UNSIGNED NULL COMMENT '创建人；初始化数据可为空',
  version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本',
  deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY (id), UNIQUE KEY uk_employees_no (employee_no), UNIQUE KEY uk_employees_email (email),
  KEY idx_employees_status_name (employment_status, full_name), KEY idx_employees_creator (created_by),
  CONSTRAINT fk_employees_creator FOREIGN KEY (created_by) REFERENCES employees(id),
  CONSTRAINT ck_employees_deleted CHECK (deleted IN (0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='员工主数据';

CREATE TABLE sys_users (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '系统用户主键',
  employee_id BIGINT UNSIGNED NOT NULL COMMENT '关联员工',
  username VARCHAR(80) NOT NULL COMMENT '登录名',
  password_hash VARCHAR(255) NOT NULL COMMENT '密码哈希',
  user_role VARCHAR(40) NOT NULL COMMENT '角色编码',
  user_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE' COMMENT 'ACTIVE/LOCKED/DISABLED',
  last_login_at DATETIME(3) NULL COMMENT '最近登录时间',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  created_by BIGINT UNSIGNED NULL COMMENT '创建人', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本',
  deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY (id), UNIQUE KEY uk_sys_users_username (username), UNIQUE KEY uk_sys_users_employee (employee_id),
  KEY idx_sys_users_status_role (user_status,user_role), KEY idx_sys_users_creator (created_by),
  CONSTRAINT fk_sys_users_employee FOREIGN KEY (employee_id) REFERENCES employees(id),
  CONSTRAINT fk_sys_users_creator FOREIGN KEY (created_by) REFERENCES employees(id),
  CONSTRAINT ck_sys_users_deleted CHECK (deleted IN (0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='系统登录账号与角色';

CREATE TABLE parties (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '客商主键', party_no VARCHAR(32) NOT NULL COMMENT '客商编号',
  party_name VARCHAR(200) NOT NULL COMMENT '客商名称', party_type VARCHAR(20) NOT NULL COMMENT 'CUSTOMER/SUPPLIER/BOTH',
  tax_no VARCHAR(40) NULL COMMENT '统一社会信用代码/税号', contact_name VARCHAR(100) NULL COMMENT '联系人',
  phone VARCHAR(32) NULL COMMENT '联系电话', email VARCHAR(190) NULL COMMENT '联系邮箱', address VARCHAR(500) NULL COMMENT '地址',
  party_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE' COMMENT '客商状态',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间', updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  created_by BIGINT UNSIGNED NULL COMMENT '创建员工', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本', deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY(id), UNIQUE KEY uk_parties_no(party_no), KEY idx_parties_name(party_name), KEY idx_parties_type_status(party_type,party_status), KEY idx_parties_tax_no(tax_no), KEY idx_parties_creator(created_by),
  CONSTRAINT fk_parties_creator FOREIGN KEY(created_by) REFERENCES employees(id), CONSTRAINT ck_parties_type CHECK(party_type IN ('CUSTOMER','SUPPLIER','BOTH')), CONSTRAINT ck_parties_deleted CHECK(deleted IN(0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='客户与供应商统一主数据';

CREATE TABLE items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '物料主键', sku VARCHAR(64) NOT NULL COMMENT 'SKU/服务编码', item_name VARCHAR(200) NOT NULL COMMENT '物料或服务名称',
  item_type VARCHAR(20) NOT NULL COMMENT 'GOODS/SERVICE', unit VARCHAR(24) NOT NULL COMMENT '计量单位', list_price DECIMAL(18,2) NOT NULL DEFAULT 0.00 COMMENT '参考单价',
  item_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE' COMMENT '物料状态',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间', updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  created_by BIGINT UNSIGNED NULL COMMENT '创建员工', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本', deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY(id), UNIQUE KEY uk_items_sku(sku), KEY idx_items_name(item_name), KEY idx_items_type_status(item_type,item_status), KEY idx_items_creator(created_by),
  CONSTRAINT fk_items_creator FOREIGN KEY(created_by) REFERENCES employees(id), CONSTRAINT ck_items_type CHECK(item_type IN('GOODS','SERVICE')), CONSTRAINT ck_items_price CHECK(list_price>=0), CONSTRAINT ck_items_deleted CHECK(deleted IN(0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='商品、物料与服务目录';

CREATE TABLE opportunities (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '商机主键', opportunity_no VARCHAR(40) NOT NULL COMMENT '商机编号', party_id BIGINT UNSIGNED NOT NULL COMMENT '潜在客户',
  opportunity_name VARCHAR(200) NOT NULL COMMENT '商机名称', stage VARCHAR(24) NOT NULL COMMENT 'LEAD/QUALIFIED/PROPOSAL/NEGOTIATION/WON/LOST',
  estimated_amount DECIMAL(18,2) NULL COMMENT '预计金额', owner_employee_id BIGINT UNSIGNED NOT NULL COMMENT '负责人', expected_close_date DATE NULL COMMENT '预计成交日期',
  opportunity_status VARCHAR(20) NOT NULL DEFAULT 'OPEN' COMMENT 'OPEN/WON/LOST/CLOSED', notes VARCHAR(2000) NULL COMMENT '备注',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间', updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  created_by BIGINT UNSIGNED NULL COMMENT '创建员工', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本', deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY(id), UNIQUE KEY uk_opportunities_no(opportunity_no), KEY idx_opportunities_owner_stage(owner_employee_id,stage,opportunity_status), KEY idx_opportunities_party(party_id,updated_at), KEY idx_opportunities_close(expected_close_date), KEY idx_opportunities_creator(created_by),
  CONSTRAINT fk_opportunities_party FOREIGN KEY(party_id) REFERENCES parties(id), CONSTRAINT fk_opportunities_owner FOREIGN KEY(owner_employee_id) REFERENCES employees(id), CONSTRAINT fk_opportunities_creator FOREIGN KEY(created_by) REFERENCES employees(id),
  CONSTRAINT ck_opportunities_amount CHECK(estimated_amount IS NULL OR estimated_amount>=0), CONSTRAINT ck_opportunities_deleted CHECK(deleted IN(0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='销售商机与销售阶段';

CREATE TABLE contracts (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '合同主键', contract_no VARCHAR(40) NOT NULL COMMENT '合同编号', party_id BIGINT UNSIGNED NOT NULL COMMENT '签约客商', opportunity_id BIGINT UNSIGNED NULL COMMENT '来源商机',
  contract_name VARCHAR(200) NOT NULL COMMENT '合同名称', contract_status VARCHAR(24) NOT NULL DEFAULT 'DRAFT' COMMENT 'DRAFT/PENDING_APPROVAL/APPROVED/REJECTED/TERMINATED',
  currency CHAR(3) NOT NULL DEFAULT 'CNY' COMMENT '币种', signed_on DATE NULL COMMENT '签约日期', effective_on DATE NULL COMMENT '生效日期', expires_on DATE NULL COMMENT '到期日期',
  approved_by BIGINT UNSIGNED NULL COMMENT '审批人', approved_at DATETIME(3) NULL COMMENT '审批时间',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间', updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
  created_by BIGINT UNSIGNED NULL COMMENT '创建员工', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本', deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY(id), UNIQUE KEY uk_contracts_no(contract_no), KEY idx_contracts_party_status(party_id,contract_status), KEY idx_contracts_status_updated(contract_status,updated_at), KEY idx_contracts_opportunity(opportunity_id), KEY idx_contracts_approver(approved_by), KEY idx_contracts_creator(created_by),
  CONSTRAINT fk_contracts_party FOREIGN KEY(party_id) REFERENCES parties(id), CONSTRAINT fk_contracts_opportunity FOREIGN KEY(opportunity_id) REFERENCES opportunities(id), CONSTRAINT fk_contracts_approver FOREIGN KEY(approved_by) REFERENCES employees(id), CONSTRAINT fk_contracts_creator FOREIGN KEY(created_by) REFERENCES employees(id),
  CONSTRAINT ck_contracts_status CHECK(contract_status IN('DRAFT','PENDING_APPROVAL','APPROVED','REJECTED','TERMINATED')), CONSTRAINT ck_contracts_dates CHECK(expires_on IS NULL OR effective_on IS NULL OR expires_on>=effective_on), CONSTRAINT ck_contracts_separation CHECK(approved_by IS NULL OR created_by IS NULL OR approved_by<>created_by), CONSTRAINT ck_contracts_deleted CHECK(deleted IN(0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='合同主表；金额从合同明细实时汇总，不存冗余合同额或已开票额';

CREATE TABLE contract_lines (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '合同明细主键', contract_id BIGINT UNSIGNED NOT NULL COMMENT '合同', line_no SMALLINT UNSIGNED NOT NULL COMMENT '行号', item_id BIGINT UNSIGNED NULL COMMENT '关联商品/服务',
  description VARCHAR(500) NOT NULL COMMENT '项目描述', quantity DECIMAL(18,3) NOT NULL COMMENT '数量', unit VARCHAR(24) NOT NULL COMMENT '单位快照', unit_price DECIMAL(18,2) NOT NULL COMMENT '含税/约定单价', tax_rate DECIMAL(7,4) NOT NULL DEFAULT 0.0000 COMMENT '税率',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间', updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间', created_by BIGINT UNSIGNED NULL COMMENT '创建员工', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本', deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY(id), UNIQUE KEY uk_contract_lines_no(contract_id,line_no), KEY idx_contract_lines_item(item_id), KEY idx_contract_lines_creator(created_by),
  CONSTRAINT fk_contract_lines_contract FOREIGN KEY(contract_id) REFERENCES contracts(id), CONSTRAINT fk_contract_lines_item FOREIGN KEY(item_id) REFERENCES items(id), CONSTRAINT fk_contract_lines_creator FOREIGN KEY(created_by) REFERENCES employees(id),
  CONSTRAINT ck_contract_lines_qty CHECK(quantity>0), CONSTRAINT ck_contract_lines_price CHECK(unit_price>=0), CONSTRAINT ck_contract_lines_tax CHECK(tax_rate BETWEEN 0 AND 1), CONSTRAINT ck_contract_lines_deleted CHECK(deleted IN(0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='合同条款明细；金额按数量乘单价计算';

CREATE TABLE projects (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '项目主键', project_no VARCHAR(40) NOT NULL COMMENT '项目编号', contract_id BIGINT UNSIGNED NULL COMMENT '来源合同', party_id BIGINT UNSIGNED NOT NULL COMMENT '客户',
  project_name VARCHAR(200) NOT NULL COMMENT '项目名称', project_status VARCHAR(24) NOT NULL DEFAULT 'PLANNING' COMMENT 'PLANNING/IN_PROGRESS/ON_HOLD/COMPLETED/CANCELLED', manager_employee_id BIGINT UNSIGNED NOT NULL COMMENT '项目经理', approved_budget DECIMAL(18,2) NOT NULL DEFAULT 0.00 COMMENT '批准预算', start_date DATE NULL COMMENT '开始日期', end_date DATE NULL COMMENT '结束日期',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间', updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间', created_by BIGINT UNSIGNED NULL COMMENT '创建员工', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本', deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY(id), UNIQUE KEY uk_projects_no(project_no), KEY idx_projects_manager_status(manager_employee_id,project_status), KEY idx_projects_party(party_id,project_status), KEY idx_projects_contract(contract_id), KEY idx_projects_creator(created_by),
  CONSTRAINT fk_projects_contract FOREIGN KEY(contract_id) REFERENCES contracts(id), CONSTRAINT fk_projects_party FOREIGN KEY(party_id) REFERENCES parties(id), CONSTRAINT fk_projects_manager FOREIGN KEY(manager_employee_id) REFERENCES employees(id), CONSTRAINT fk_projects_creator FOREIGN KEY(created_by) REFERENCES employees(id), CONSTRAINT ck_projects_budget CHECK(approved_budget>=0), CONSTRAINT ck_projects_deleted CHECK(deleted IN(0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='交付项目';

CREATE TABLE timesheets (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '工时主键', project_id BIGINT UNSIGNED NOT NULL COMMENT '项目', employee_id BIGINT UNSIGNED NOT NULL COMMENT '填报员工', work_date DATE NOT NULL COMMENT '工作日期',
  started_at TIME NULL COMMENT '开始时间', ended_at TIME NULL COMMENT '结束时间', hours DECIMAL(8,2) NOT NULL COMMENT '工时小时数', billable TINYINT(1) NOT NULL DEFAULT 1 COMMENT '是否可计费', hourly_rate DECIMAL(18,2) NOT NULL DEFAULT 0.00 COMMENT '计费时薪快照', approval_status VARCHAR(20) NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING/APPROVED/REJECTED', approved_by BIGINT UNSIGNED NULL COMMENT '审批人', approved_at DATETIME(3) NULL COMMENT '审批时间', description VARCHAR(1000) NULL COMMENT '工作说明',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间', updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间', created_by BIGINT UNSIGNED NULL COMMENT '创建员工', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本', deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY(id), KEY idx_timesheets_project_date(project_id,work_date), KEY idx_timesheets_employee_date(employee_id,work_date), KEY idx_timesheets_approval(approval_status,work_date), KEY idx_timesheets_approver(approved_by), KEY idx_timesheets_creator(created_by),
  CONSTRAINT fk_timesheets_project FOREIGN KEY(project_id) REFERENCES projects(id), CONSTRAINT fk_timesheets_employee FOREIGN KEY(employee_id) REFERENCES employees(id), CONSTRAINT fk_timesheets_approver FOREIGN KEY(approved_by) REFERENCES employees(id), CONSTRAINT fk_timesheets_creator FOREIGN KEY(created_by) REFERENCES employees(id), CONSTRAINT ck_timesheets_hours CHECK(hours>0 AND hours<=24), CONSTRAINT ck_timesheets_rate CHECK(hourly_rate>=0), CONSTRAINT ck_timesheets_deleted CHECK(deleted IN(0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='员工项目工时';

CREATE TABLE purchase_orders (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '采购单主键', po_no VARCHAR(40) NOT NULL COMMENT '采购单号', supplier_party_id BIGINT UNSIGNED NOT NULL COMMENT '供应商', project_id BIGINT UNSIGNED NULL COMMENT '关联项目', order_status VARCHAR(24) NOT NULL DEFAULT 'DRAFT' COMMENT 'DRAFT/PENDING_APPROVAL/APPROVED/RECEIVING/CLOSED/CANCELLED', ordered_on DATE NOT NULL COMMENT '下单日期', expected_on DATE NULL COMMENT '预计到货日', approved_by BIGINT UNSIGNED NULL COMMENT '审批人', approved_at DATETIME(3) NULL COMMENT '审批时间',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间', updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间', created_by BIGINT UNSIGNED NULL COMMENT '创建员工', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本', deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY(id), UNIQUE KEY uk_purchase_orders_no(po_no), KEY idx_purchase_orders_supplier_status(supplier_party_id,order_status,ordered_on), KEY idx_purchase_orders_project(project_id), KEY idx_purchase_orders_approver(approved_by), KEY idx_purchase_orders_creator(created_by),
  CONSTRAINT fk_purchase_orders_supplier FOREIGN KEY(supplier_party_id) REFERENCES parties(id), CONSTRAINT fk_purchase_orders_project FOREIGN KEY(project_id) REFERENCES projects(id), CONSTRAINT fk_purchase_orders_approver FOREIGN KEY(approved_by) REFERENCES employees(id), CONSTRAINT fk_purchase_orders_creator FOREIGN KEY(created_by) REFERENCES employees(id), CONSTRAINT ck_purchase_orders_deleted CHECK(deleted IN(0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='采购订单';

CREATE TABLE purchase_order_lines (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '采购明细主键', purchase_order_id BIGINT UNSIGNED NOT NULL COMMENT '采购订单', line_no SMALLINT UNSIGNED NOT NULL COMMENT '行号', item_id BIGINT UNSIGNED NOT NULL COMMENT '物料', description VARCHAR(500) NULL COMMENT '描述快照', ordered_quantity DECIMAL(18,3) NOT NULL COMMENT '订购数量', unit_cost DECIMAL(18,2) NOT NULL COMMENT '采购单价',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间', updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间', created_by BIGINT UNSIGNED NULL COMMENT '创建员工', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本', deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY(id), UNIQUE KEY uk_po_lines_no(purchase_order_id,line_no), KEY idx_po_lines_item(item_id), KEY idx_po_lines_creator(created_by),
  CONSTRAINT fk_po_lines_order FOREIGN KEY(purchase_order_id) REFERENCES purchase_orders(id), CONSTRAINT fk_po_lines_item FOREIGN KEY(item_id) REFERENCES items(id), CONSTRAINT fk_po_lines_creator FOREIGN KEY(created_by) REFERENCES employees(id), CONSTRAINT ck_po_lines_qty CHECK(ordered_quantity>0), CONSTRAINT ck_po_lines_cost CHECK(unit_cost>=0), CONSTRAINT ck_po_lines_deleted CHECK(deleted IN(0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='采购订单明细';

CREATE TABLE stock_moves (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '库存流水主键', item_id BIGINT UNSIGNED NOT NULL COMMENT '物料', warehouse_code VARCHAR(40) NOT NULL COMMENT '仓库编码', movement_type VARCHAR(24) NOT NULL COMMENT 'RECEIPT/ISSUE/RETURN/ADJUSTMENT/TRANSFER_IN/TRANSFER_OUT',
  quantity_delta DECIMAL(18,3) NOT NULL COMMENT '有符号数量；入库为正、出库为负', unit_cost DECIMAL(18,2) NULL COMMENT '成本单价快照', source_type VARCHAR(32) NULL COMMENT '来源单据类型', source_line_id BIGINT UNSIGNED NULL COMMENT '来源单据明细ID', moved_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '业务发生时间', reference_no VARCHAR(80) NULL COMMENT '外部/来源单据编号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间', updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间', created_by BIGINT UNSIGNED NULL COMMENT '创建员工', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本', deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY(id), KEY idx_stock_item_warehouse_time(item_id,warehouse_code,moved_at,id), KEY idx_stock_source(source_type,source_line_id), KEY idx_stock_moved_at(moved_at), KEY idx_stock_creator(created_by),
  CONSTRAINT fk_stock_moves_item FOREIGN KEY(item_id) REFERENCES items(id), CONSTRAINT fk_stock_moves_creator FOREIGN KEY(created_by) REFERENCES employees(id), CONSTRAINT ck_stock_move_nonzero CHECK(quantity_delta<>0), CONSTRAINT ck_stock_move_type CHECK(movement_type IN('RECEIPT','ISSUE','RETURN','ADJUSTMENT','TRANSFER_IN','TRANSFER_OUT')), CONSTRAINT ck_stock_moves_deleted CHECK(deleted IN(0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='不可变库存流水；不保存库存结存列';

CREATE TABLE invoices (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '发票主键', invoice_no VARCHAR(50) NOT NULL COMMENT '发票号码', contract_id BIGINT UNSIGNED NOT NULL COMMENT '关联合同', invoice_status VARCHAR(20) NOT NULL DEFAULT 'ISSUED' COMMENT 'DRAFT/ISSUED/VOID', invoice_date DATE NOT NULL COMMENT '开票日期', due_date DATE NULL COMMENT '到期日', amount DECIMAL(18,2) NOT NULL COMMENT '本张发票金额', currency CHAR(3) NOT NULL DEFAULT 'CNY' COMMENT '币种', tax_no VARCHAR(40) NULL COMMENT '发票号码/税务信息',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间', updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间', created_by BIGINT UNSIGNED NULL COMMENT '创建员工', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本', deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY(id), UNIQUE KEY uk_invoices_no(invoice_no), KEY idx_invoices_contract_date(contract_id,invoice_date), KEY idx_invoices_status_due(invoice_status,due_date), KEY idx_invoices_creator(created_by),
  CONSTRAINT fk_invoices_contract FOREIGN KEY(contract_id) REFERENCES contracts(id), CONSTRAINT fk_invoices_creator FOREIGN KEY(created_by) REFERENCES employees(id), CONSTRAINT ck_invoices_amount CHECK(amount>0), CONSTRAINT ck_invoices_status CHECK(invoice_status IN('DRAFT','ISSUED','VOID')), CONSTRAINT ck_invoices_deleted CHECK(deleted IN(0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='发票原始单据；合同已开票额通过有效发票聚合';

CREATE TABLE payments (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '收付款主键', payment_no VARCHAR(50) NOT NULL COMMENT '收付款编号', party_id BIGINT UNSIGNED NOT NULL COMMENT '付款/收款客商', payment_direction VARCHAR(12) NOT NULL COMMENT 'RECEIPT/PAYMENT', payment_status VARCHAR(20) NOT NULL DEFAULT 'POSTED' COMMENT 'DRAFT/POSTED/VOID', payment_date DATE NOT NULL COMMENT '收付款日期', amount DECIMAL(18,2) NOT NULL COMMENT '该笔资金金额', currency CHAR(3) NOT NULL DEFAULT 'CNY' COMMENT '币种', external_reference VARCHAR(100) NULL COMMENT '银行流水号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间', updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间', created_by BIGINT UNSIGNED NULL COMMENT '创建员工', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本', deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY(id), UNIQUE KEY uk_payments_no(payment_no), KEY idx_payments_party_date(party_id,payment_date), KEY idx_payments_direction_status(payment_direction,payment_status,payment_date), KEY idx_payments_creator(created_by),
  CONSTRAINT fk_payments_party FOREIGN KEY(party_id) REFERENCES parties(id), CONSTRAINT fk_payments_creator FOREIGN KEY(created_by) REFERENCES employees(id), CONSTRAINT ck_payments_direction CHECK(payment_direction IN('RECEIPT','PAYMENT')), CONSTRAINT ck_payments_status CHECK(payment_status IN('DRAFT','POSTED','VOID')), CONSTRAINT ck_payments_amount CHECK(amount>0), CONSTRAINT ck_payments_deleted CHECK(deleted IN(0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='收付款原始流水';

CREATE TABLE payment_allocations (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '核销分配主键', payment_id BIGINT UNSIGNED NOT NULL COMMENT '收付款流水', invoice_id BIGINT UNSIGNED NOT NULL COMMENT '核销发票', allocated_amount DECIMAL(18,2) NOT NULL COMMENT '本次核销金额', allocated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '核销时间',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间', updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间', created_by BIGINT UNSIGNED NULL COMMENT '创建员工', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本', deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY(id), UNIQUE KEY uk_alloc_payment_invoice(payment_id,invoice_id), KEY idx_alloc_invoice(invoice_id,allocated_at), KEY idx_alloc_creator(created_by),
  CONSTRAINT fk_alloc_payment FOREIGN KEY(payment_id) REFERENCES payments(id), CONSTRAINT fk_alloc_invoice FOREIGN KEY(invoice_id) REFERENCES invoices(id), CONSTRAINT fk_alloc_creator FOREIGN KEY(created_by) REFERENCES employees(id), CONSTRAINT ck_alloc_amount CHECK(allocated_amount>0), CONSTRAINT ck_alloc_deleted CHECK(deleted IN(0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='收付款与发票核销关系；核销总额通过流水聚合';

CREATE TABLE expenses (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '费用主键', expense_no VARCHAR(40) NOT NULL COMMENT '费用单号', employee_id BIGINT UNSIGNED NOT NULL COMMENT '报销员工', project_id BIGINT UNSIGNED NULL COMMENT '关联项目', expense_date DATE NOT NULL COMMENT '费用发生日期', category VARCHAR(40) NOT NULL COMMENT '费用类别', amount DECIMAL(18,2) NOT NULL COMMENT '报销金额', currency CHAR(3) NOT NULL DEFAULT 'CNY' COMMENT '币种', expense_status VARCHAR(20) NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING/APPROVED/REJECTED/PAID', description VARCHAR(1000) NULL COMMENT '费用说明', approved_by BIGINT UNSIGNED NULL COMMENT '审批人', approved_at DATETIME(3) NULL COMMENT '审批时间',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间', updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间', created_by BIGINT UNSIGNED NULL COMMENT '创建员工', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本', deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY(id), UNIQUE KEY uk_expenses_no(expense_no), KEY idx_expenses_employee_date(employee_id,expense_date), KEY idx_expenses_status_date(expense_status,expense_date), KEY idx_expenses_project(project_id), KEY idx_expenses_approver(approved_by), KEY idx_expenses_creator(created_by),
  CONSTRAINT fk_expenses_employee FOREIGN KEY(employee_id) REFERENCES employees(id), CONSTRAINT fk_expenses_project FOREIGN KEY(project_id) REFERENCES projects(id), CONSTRAINT fk_expenses_approver FOREIGN KEY(approved_by) REFERENCES employees(id), CONSTRAINT fk_expenses_creator FOREIGN KEY(created_by) REFERENCES employees(id), CONSTRAINT ck_expenses_amount CHECK(amount>0), CONSTRAINT ck_expenses_separation CHECK(approved_by IS NULL OR created_by IS NULL OR approved_by<>created_by), CONSTRAINT ck_expenses_deleted CHECK(deleted IN(0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='员工费用与报销';

CREATE TABLE audit_logs (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '审计日志主键', actor_user_id BIGINT UNSIGNED NULL COMMENT '操作用户', action VARCHAR(60) NOT NULL COMMENT '操作编码', entity_type VARCHAR(60) NOT NULL COMMENT '实体类型', entity_id BIGINT UNSIGNED NULL COMMENT '实体主键', trace_id VARCHAR(100) NULL COMMENT '请求追踪ID', before_data JSON NULL COMMENT '变更前数据', after_data JSON NULL COMMENT '变更后数据', source_ip VARCHAR(45) NULL COMMENT '来源IP',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间', updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间', created_by BIGINT UNSIGNED NULL COMMENT '写入日志的员工', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本', deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记；审计记录通常不删除',
  PRIMARY KEY(id), KEY idx_audit_entity(entity_type,entity_id,created_at), KEY idx_audit_actor(actor_user_id,created_at), KEY idx_audit_trace(trace_id), KEY idx_audit_creator(created_by),
  CONSTRAINT fk_audit_user FOREIGN KEY(actor_user_id) REFERENCES sys_users(id), CONSTRAINT fk_audit_creator FOREIGN KEY(created_by) REFERENCES employees(id), CONSTRAINT ck_audit_deleted CHECK(deleted IN(0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='不可变操作审计日志';

CREATE TABLE idempotency_keys (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '幂等记录主键', request_scope VARCHAR(120) NOT NULL COMMENT '接口/操作范围', idempotency_key VARCHAR(160) NOT NULL COMMENT '客户端幂等键', request_hash CHAR(64) NOT NULL COMMENT '请求内容SHA-256', response_code SMALLINT UNSIGNED NULL COMMENT '处理结果HTTP状态', response_body JSON NULL COMMENT '已完成请求响应快照', processing_status VARCHAR(16) NOT NULL DEFAULT 'PROCESSING' COMMENT 'PROCESSING/COMPLETED/FAILED', expires_at DATETIME(3) NULL COMMENT '幂等记录保留期限',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间', updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间', created_by BIGINT UNSIGNED NULL COMMENT '请求用户', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本', deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY(id), UNIQUE KEY uk_idempotency_scope_key(request_scope,idempotency_key), KEY idx_idempotency_expiry(expires_at,processing_status), KEY idx_idempotency_creator(created_by),
  CONSTRAINT fk_idempotency_creator FOREIGN KEY(created_by) REFERENCES employees(id), CONSTRAINT ck_idempotency_status CHECK(processing_status IN('PROCESSING','COMPLETED','FAILED')), CONSTRAINT ck_idempotency_deleted CHECK(deleted IN(0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='写接口幂等请求记录';

CREATE TABLE sequence_no (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '序列主键', sequence_key VARCHAR(80) NOT NULL COMMENT '单据类别', period_key CHAR(6) NOT NULL COMMENT '年月周期YYYYMM', next_value BIGINT UNSIGNED NOT NULL DEFAULT 1 COMMENT '下一可分配序号',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间', updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间', created_by BIGINT UNSIGNED NULL COMMENT '初始化员工', version BIGINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '乐观锁版本', deleted TINYINT(1) NOT NULL DEFAULT 0 COMMENT '软删除标记',
  PRIMARY KEY(id), UNIQUE KEY uk_sequence_period(sequence_key,period_key), KEY idx_sequence_creator(created_by), CONSTRAINT fk_sequence_creator FOREIGN KEY(created_by) REFERENCES employees(id), CONSTRAINT ck_sequence_next CHECK(next_value>0), CONSTRAINT ck_sequence_deleted CHECK(deleted IN(0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='按业务类型和月份分段的单号序列';
