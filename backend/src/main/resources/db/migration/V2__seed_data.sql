INSERT INTO employees(username,password_hash,display_name,role,status) VALUES
('admin','$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy','系统管理员','ADMIN','ACTIVE'),
('alice','$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy','林晓','USER','ACTIVE'),
('bob','$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy','王晨','USER','ACTIVE');
INSERT INTO business_partners(code,name,partner_type,contact_name,phone,status) VALUES
('BP-DEMO001','星河科技有限公司','CUSTOMER','张经理','13800000001','ACTIVE'),
('BP-DEMO002','远山控股集团','CUSTOMER','刘经理','13800000002','ACTIVE'),
('BP-DEMO003','青禾医疗科技','SUPPLIER','陈经理','13800000003','ACTIVE');
INSERT INTO contracts(contract_no,name,partner_id,amount,invoiced_amount,status,created_by,sign_date) VALUES
('HT-DEMO-001','星河科技平台实施合同',1,680000.00,0.00,'DRAFT',2,'2026-12-01'),
('HT-DEMO-002','远山供应链服务合同',2,420000.00,120000.00,'APPROVED',3,'2026-11-15');
INSERT INTO projects(project_no,name,partner_id,status,budget,start_date,end_date) VALUES
('PRJ-DEMO-001','星河科技数字化平台',1,'IN_PROGRESS',520000.00,'2026-12-01','2027-04-30'),
('PRJ-DEMO-002','远山集团供应链系统',2,'PLANNING',360000.00,'2027-01-01','2027-06-30');
