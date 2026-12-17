CREATE TABLE opportunities (
    id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    opportunity_no VARCHAR(40) NOT NULL UNIQUE,
    name VARCHAR(200) NOT NULL,
    partner_id BIGINT NOT NULL,
    amount DECIMAL(18,2) NOT NULL,
    stage VARCHAR(24) NOT NULL DEFAULT 'NEW',
    expected_close_date DATE NULL,
    created_by BIGINT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_opportunity_partner FOREIGN KEY (partner_id) REFERENCES business_partners(id),
    CONSTRAINT fk_opportunity_creator FOREIGN KEY (created_by) REFERENCES employees(id),
    CONSTRAINT ck_opportunity_amount CHECK (amount > 0),
    CONSTRAINT ck_opportunity_stage CHECK (stage IN ('NEW','QUALIFYING','PROPOSAL','NEGOTIATION','WON','LOST')),
    INDEX idx_opportunities_partner (partner_id),
    INDEX idx_opportunities_stage_created (stage, created_at),
    INDEX idx_opportunities_created (created_at, id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
