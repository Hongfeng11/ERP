package com.example.erp.entity;

import com.baomidou.mybatisplus.annotation.*;
import com.example.erp.domain.ContractStatus;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@TableName("contracts")
public class ErpContract {
    @TableId(type=IdType.AUTO) public Long id;
    public String contractNo;
    public String name;
    public Long partnerId;
    public BigDecimal amount;
    public BigDecimal invoicedAmount;
    public ContractStatus status;
    public Long createdBy;
    public Long approvedBy;
    public LocalDate signDate;
    @TableField(fill=FieldFill.INSERT) public LocalDateTime createdAt;
    @TableField(fill=FieldFill.INSERT_UPDATE) public LocalDateTime updatedAt;
}
