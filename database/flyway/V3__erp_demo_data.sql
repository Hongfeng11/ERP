-- All business dates below are relative to the migration date; reruns are controlled by Flyway history.
INSERT INTO employees(id,employee_no,full_name,department,job_title,email,employment_status,hired_on,created_by) VALUES
(1,'EMP-0001','系统管理员','信息技术部','系统管理员','admin@example.test','ACTIVE',DATE_SUB(CURRENT_DATE,INTERVAL 900 DAY),NULL),
(2,'EMP-0002','林晓','销售部','客户经理','lin.xiao@example.test','ACTIVE',DATE_SUB(CURRENT_DATE,INTERVAL 420 DAY),1),
(3,'EMP-0003','王晨','交付部','项目经理','wang.chen@example.test','ACTIVE',DATE_SUB(CURRENT_DATE,INTERVAL 300 DAY),1),
(4,'EMP-0004','陈雨','财务部','财务专员','chen.yu@example.test','ACTIVE',DATE_SUB(CURRENT_DATE,INTERVAL 240 DAY),1);

INSERT INTO sys_users(id,employee_id,username,password_hash,user_role,user_status,created_by) VALUES
(1,1,'admin','$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy','ADMIN','ACTIVE',1),
(2,2,'linxiao','$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy','SALES','ACTIVE',1),
(3,3,'wangchen','$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy','PROJECT_MANAGER','ACTIVE',1),
(4,4,'chenyu','$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy','FINANCE','ACTIVE',1);

INSERT INTO parties(id,party_no,party_name,party_type,tax_no,contact_name,phone,email,party_status,created_by) VALUES
(1,'PTY-0001','星河科技有限公司','CUSTOMER','91310000DEMO00001','周经理','13800000001','zhou@example.test','ACTIVE',2),
(2,'PTY-0002','远山控股集团','CUSTOMER','91310000DEMO00002','刘经理','13800000002','liu@example.test','ACTIVE',2),
(3,'PTY-0003','北辰工业供应链','SUPPLIER','91310000DEMO00003','赵经理','13800000003','zhao@example.test','ACTIVE',1);

INSERT INTO items(id,sku,item_name,item_type,unit,list_price,item_status,created_by) VALUES
(1,'SVC-ERP-IMPL','ERP 实施服务','SERVICE','人天',1800.00,'ACTIVE',1),
(2,'HW-GATEWAY-01','工业边缘网关','GOODS','台',3200.00,'ACTIVE',1),
(3,'HW-SENSOR-02','工业传感器','GOODS','件',680.00,'ACTIVE',1);

INSERT INTO opportunities(id,opportunity_no,party_id,opportunity_name,stage,estimated_amount,owner_employee_id,expected_close_date,opportunity_status,created_by) VALUES
(1,'OPP-2026-001',1,'星河科技经营管理平台升级','NEGOTIATION',268000.00,2,DATE_ADD(CURRENT_DATE,INTERVAL 21 DAY),'OPEN',2),
(2,'OPP-2026-002',2,'远山集团供应链协同项目','PROPOSAL',186000.00,2,DATE_ADD(CURRENT_DATE,INTERVAL 45 DAY),'OPEN',2);

INSERT INTO contracts(id,contract_no,party_id,opportunity_id,contract_name,contract_status,currency,signed_on,effective_on,expires_on,approved_by,approved_at,created_by) VALUES
(1,'CTR-2026-001',1,1,'星河科技 ERP 实施合同','APPROVED','CNY',DATE_SUB(CURRENT_DATE,INTERVAL 20 DAY),DATE_SUB(CURRENT_DATE,INTERVAL 15 DAY),DATE_ADD(CURRENT_DATE,INTERVAL 350 DAY),1,DATE_SUB(CURRENT_DATE,INTERVAL 19 DAY),2),
(2,'CTR-2026-002',2,2,'远山集团网关采购及实施合同','APPROVED','CNY',DATE_SUB(CURRENT_DATE,INTERVAL 10 DAY),DATE_SUB(CURRENT_DATE,INTERVAL 8 DAY),DATE_ADD(CURRENT_DATE,INTERVAL 355 DAY),1,DATE_SUB(CURRENT_DATE,INTERVAL 9 DAY),2),
(3,'CTR-2026-003',1,NULL,'星河科技后续优化服务合同','DRAFT','CNY',NULL,NULL,NULL,NULL,NULL,2);

INSERT INTO contract_lines(id,contract_id,line_no,item_id,description,quantity,unit,unit_price,tax_rate,created_by) VALUES
(1,1,1,1,'ERP 实施与配置',100.000,'人天',1800.00,0.0600,2),
(2,1,2,1,'上线后运维支持',48.000,'人天',1500.00,0.0600,2),
(3,2,1,2,'工业边缘网关设备',40.000,'台',3200.00,0.1300,2),
(4,2,2,1,'设备集成实施',30.000,'人天',1600.00,0.0600,2),
(5,3,1,1,'年度优化服务',60.000,'人天',1500.00,0.0600,2);

INSERT INTO projects(id,project_no,contract_id,party_id,project_name,project_status,manager_employee_id,approved_budget,start_date,end_date,created_by) VALUES
(1,'PRJ-2026-001',1,1,'星河科技 ERP 实施项目','IN_PROGRESS',3,245000.00,DATE_SUB(CURRENT_DATE,INTERVAL 12 DAY),DATE_ADD(CURRENT_DATE,INTERVAL 100 DAY),3),
(2,'PRJ-2026-002',2,2,'远山集团供应链协同项目','PLANNING',3,180000.00,DATE_ADD(CURRENT_DATE,INTERVAL 10 DAY),DATE_ADD(CURRENT_DATE,INTERVAL 140 DAY),3);

INSERT INTO timesheets(id,project_id,employee_id,work_date,started_at,ended_at,hours,billable,hourly_rate,approval_status,approved_by,approved_at,description,created_by) VALUES
(1,1,3,DATE_SUB(CURRENT_DATE,INTERVAL 2 DAY),'09:00:00','17:00:00',7.50,1,1200.00,'APPROVED',1,CURRENT_TIMESTAMP(3),'完成业务流程梳理',3),
(2,1,2,DATE_SUB(CURRENT_DATE,INTERVAL 1 DAY),'09:30:00','17:30:00',6.00,1,900.00,'PENDING',NULL,NULL,'客户需求确认会议',2),
(3,2,3,CURRENT_DATE,'09:00:00','12:00:00',3.00,1,1200.00,'PENDING',NULL,NULL,'项目启动准备',3);

INSERT INTO purchase_orders(id,po_no,supplier_party_id,project_id,order_status,ordered_on,expected_on,approved_by,approved_at,created_by) VALUES
(1,'PO-2026-001',3,1,'RECEIVING',DATE_SUB(CURRENT_DATE,INTERVAL 5 DAY),DATE_ADD(CURRENT_DATE,INTERVAL 2 DAY),1,DATE_SUB(CURRENT_DATE,INTERVAL 4 DAY),3);
INSERT INTO purchase_order_lines(id,purchase_order_id,line_no,item_id,description,ordered_quantity,unit_cost,created_by) VALUES
(1,1,1,2,'工业边缘网关设备',12.000,2500.00,3),
(2,1,2,3,'工业传感器',25.000,480.00,3);

INSERT INTO stock_moves(id,item_id,warehouse_code,movement_type,quantity_delta,unit_cost,source_type,source_line_id,moved_at,reference_no,created_by) VALUES
(1,2,'SH-01','RECEIPT',8.000,2500.00,'PO_LINE',1,DATE_SUB(CURRENT_TIMESTAMP(3),INTERVAL 3 DAY),'PO-2026-001',1),
(2,2,'SH-01','ISSUE',-2.000,2500.00,'PROJECT',1,DATE_SUB(CURRENT_TIMESTAMP(3),INTERVAL 1 DAY),'PRJ-2026-001',3),
(3,3,'SH-01','RECEIPT',20.000,480.00,'PO_LINE',2,DATE_SUB(CURRENT_TIMESTAMP(3),INTERVAL 2 DAY),'PO-2026-001',1);

INSERT INTO invoices(id,invoice_no,contract_id,invoice_status,invoice_date,due_date,amount,currency,created_by) VALUES
(1,'INV-2026-001',1,'ISSUED',DATE_SUB(CURRENT_DATE,INTERVAL 14 DAY),DATE_SUB(CURRENT_DATE,INTERVAL 1 DAY),80000.00,'CNY',4),
(2,'INV-2026-002',2,'ISSUED',DATE_SUB(CURRENT_DATE,INTERVAL 5 DAY),DATE_ADD(CURRENT_DATE,INTERVAL 25 DAY),60000.00,'CNY',4);

INSERT INTO payments(id,payment_no,party_id,payment_direction,payment_status,payment_date,amount,currency,external_reference,created_by) VALUES
(1,'PAY-2026-001',1,'RECEIPT','POSTED',DATE_SUB(CURRENT_DATE,INTERVAL 3 DAY),50000.00,'CNY','BANK-DEMO-001',4),
(2,'PAY-2026-002',2,'RECEIPT','POSTED',DATE_SUB(CURRENT_DATE,INTERVAL 1 DAY),25000.00,'CNY','BANK-DEMO-002',4);
INSERT INTO payment_allocations(id,payment_id,invoice_id,allocated_amount,allocated_at,created_by) VALUES
(1,1,1,50000.00,DATE_SUB(CURRENT_TIMESTAMP(3),INTERVAL 3 DAY),4),
(2,2,2,25000.00,DATE_SUB(CURRENT_TIMESTAMP(3),INTERVAL 1 DAY),4);

INSERT INTO expenses(id,expense_no,employee_id,project_id,expense_date,category,amount,currency,expense_status,description,approved_by,approved_at,created_by) VALUES
(1,'EXP-2026-001',3,1,DATE_SUB(CURRENT_DATE,INTERVAL 2 DAY),'TRAVEL',860.50,'CNY','APPROVED','客户现场交通与住宿',1,DATE_SUB(CURRENT_TIMESTAMP(3),INTERVAL 1 DAY),3),
(2,'EXP-2026-002',2,1,CURRENT_DATE,'MEAL',186.00,'CNY','PENDING','客户需求讨论工作餐',NULL,NULL,2);

INSERT INTO audit_logs(id,actor_user_id,action,entity_type,entity_id,trace_id,after_data,source_ip,created_by) VALUES
(1,2,'CONTRACT_SUBMIT','CONTRACT',1,'demo-trace-001',JSON_OBJECT('status','PENDING_APPROVAL'),'127.0.0.1',2),
(2,1,'CONTRACT_APPROVE','CONTRACT',1,'demo-trace-002',JSON_OBJECT('status','APPROVED'),'127.0.0.1',1);
INSERT INTO idempotency_keys(id,request_scope,idempotency_key,request_hash,response_code,response_body,processing_status,expires_at,created_by) VALUES
(1,'POST:/api/v1/contracts/1/submit','demo-submit-key-001',REPEAT('a',64),200,JSON_OBJECT('contractId',1,'status','PENDING_APPROVAL'),'COMPLETED',DATE_ADD(CURRENT_TIMESTAMP(3),INTERVAL 1 DAY),2);
INSERT INTO sequence_no(id,sequence_key,period_key,next_value,created_by) VALUES
(1,'CONTRACT',DATE_FORMAT(CURRENT_DATE,'%Y%m'),4,1),
(2,'INVOICE',DATE_FORMAT(CURRENT_DATE,'%Y%m'),3,1),
(3,'PURCHASE_ORDER',DATE_FORMAT(CURRENT_DATE,'%Y%m'),2,1);
