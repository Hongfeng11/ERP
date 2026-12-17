package com.example.erp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import com.example.erp.domain.OpportunityStage;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@TableName("opportunities")
public class Opportunity {
    @TableId(type = IdType.AUTO) public Long id;
    public String opportunityNo;
    public String name;
    public Long partnerId;
    public BigDecimal amount;
    public OpportunityStage stage;
    public LocalDate expectedCloseDate;
    public Long createdBy;
    public LocalDateTime createdAt;
    public LocalDateTime updatedAt;
}
