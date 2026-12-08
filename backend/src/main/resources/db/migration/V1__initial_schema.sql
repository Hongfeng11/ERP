CREATE TABLE employees (
 id BIGINT PRIMARY KEY AUTO_INCREMENT, username VARCHAR(80) NOT NULL UNIQUE, password_hash VARCHAR(100) NOT NULL,
 display_name VARCHAR(100) NOT NULL, role VARCHAR(30) NOT NULL, status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE business_partners (
 id BIGINT PRIMARY KEY AUTO_INCREMENT, code VARCHAR(40) NOT NULL UNIQUE, name VARCHAR(180) NOT NULL,
 partner_type VARCHAR(30) NOT NULL, contact_name VARCHAR(100), phone VARCHAR(40), status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, INDEX idx_partner_name(name)
);
CREATE TABLE contracts (
 id BIGINT PRIMARY KEY AUTO_INCREMENT, contract_no VARCHAR(50) NOT NULL UNIQUE, name VARCHAR(200) NOT NULL,
 partner_id BIGINT NOT NULL, amount DECIMAL(18,2) NOT NULL, invoiced_amount DECIMAL(18,2) NOT NULL DEFAULT 0,
 status VARCHAR(32) NOT NULL, created_by BIGINT NOT NULL, approved_by BIGINT, sign_date DATE NOT NULL,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 CONSTRAINT fk_contract_partner FOREIGN KEY(partner_id) REFERENCES business_partners(id),
 CONSTRAINT fk_contract_creator FOREIGN KEY(created_by) REFERENCES employees(id),
 CONSTRAINT fk_contract_approver FOREIGN KEY(approved_by) REFERENCES employees(id), INDEX idx_contract_status(status)
);
CREATE TABLE projects (
 id BIGINT PRIMARY KEY AUTO_INCREMENT, project_no VARCHAR(50) NOT NULL UNIQUE, name VARCHAR(200) NOT NULL,
 partner_id BIGINT, status VARCHAR(32) NOT NULL, budget DECIMAL(18,2) NOT NULL DEFAULT 0,
 start_date DATE, end_date DATE, CONSTRAINT fk_project_partner FOREIGN KEY(partner_id) REFERENCES business_partners(id)
);
CREATE TABLE audit_logs (
 id BIGINT PRIMARY KEY AUTO_INCREMENT, actor_id BIGINT NOT NULL, action VARCHAR(40) NOT NULL,
 entity_type VARCHAR(40) NOT NULL, entity_id BIGINT NOT NULL, details VARCHAR(1000), trace_id VARCHAR(100),
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, INDEX idx_audit_entity(entity_type,entity_id), INDEX idx_audit_actor(actor_id)
);
CREATE TABLE idempotency_records (
 id BIGINT PRIMARY KEY AUTO_INCREMENT, idempotency_key VARCHAR(120) NOT NULL UNIQUE,
 actor_id BIGINT NOT NULL, operation VARCHAR(80) NOT NULL, entity_id BIGINT NOT NULL,
 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_idempotency_actor FOREIGN KEY(actor_id) REFERENCES employees(id), INDEX idx_idempotency_actor(actor_id)
);
