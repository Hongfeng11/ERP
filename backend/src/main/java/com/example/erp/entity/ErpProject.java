package com.example.erp.entity;

import com.baomidou.mybatisplus.annotation.*;
import java.math.BigDecimal;
import java.time.LocalDate;

@TableName("projects")
public class ErpProject {
    @TableId(type=IdType.AUTO) public Long id;
    public String projectNo;
    public String name;
    public Long partnerId;
    public String status;
    public BigDecimal budget;
    public LocalDate startDate;
    public LocalDate endDate;
}
