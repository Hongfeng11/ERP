package com.example.erp.domain;

public enum ContractStatus {
    DRAFT, PENDING_APPROVAL, APPROVED, REJECTED;
    public boolean canTransitionTo(ContractStatus next) {
        return (this==DRAFT && next==PENDING_APPROVAL) || (this==PENDING_APPROVAL && (next==APPROVED||next==REJECTED));
    }
}
