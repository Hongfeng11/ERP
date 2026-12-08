package com.example.erp.entity;
import com.baomidou.mybatisplus.annotation.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;
@TableName("invoices") public class InvoiceRecord { @TableId(type=IdType.AUTO) public Long id; public Long contractId; public BigDecimal amount; public Long createdBy; @TableField(fill=FieldFill.INSERT) public LocalDateTime createdAt; }
