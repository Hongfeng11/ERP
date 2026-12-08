CREATE TABLE stock_items (
 id BIGINT PRIMARY KEY AUTO_INCREMENT, sku VARCHAR(60) NOT NULL UNIQUE, name VARCHAR(180) NOT NULL,
 quantity DECIMAL(18,3) NOT NULL DEFAULT 0, warehouse VARCHAR(100) NOT NULL
);
CREATE TABLE invoices (
 id BIGINT PRIMARY KEY AUTO_INCREMENT, contract_id BIGINT NOT NULL, amount DECIMAL(18,2) NOT NULL,
 created_by BIGINT NOT NULL, created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_invoice_contract FOREIGN KEY(contract_id) REFERENCES contracts(id),
 CONSTRAINT fk_invoice_creator FOREIGN KEY(created_by) REFERENCES employees(id)
);
INSERT INTO stock_items(sku,name,quantity,warehouse) VALUES
('SKU-001','工业传感器',120.000,'上海一号仓'),('SKU-002','边缘计算网关',36.000,'上海一号仓'),('SKU-003','条码扫描终端',8.000,'苏州二号仓');
