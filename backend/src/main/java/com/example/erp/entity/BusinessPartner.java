package com.example.erp.entity;

import com.baomidou.mybatisplus.annotation.*;
import java.time.LocalDateTime;

@TableName("business_partners")
public class BusinessPartner {
    @TableId(type=IdType.AUTO) public Long id;
    public String code;
    public String name;
    public String partnerType;
    public String contactName;
    public String phone;
    public String status;
    @TableField(fill=FieldFill.INSERT) public LocalDateTime createdAt;
}
