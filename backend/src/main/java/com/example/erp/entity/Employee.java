package com.example.erp.entity;

import com.baomidou.mybatisplus.annotation.*;
import java.time.LocalDateTime;

@TableName("employees")
public class Employee {
    @TableId(type=IdType.AUTO) public Long id;
    public String username;
    public String passwordHash;
    public String displayName;
    public String role;
    public String status;
    @TableField(fill=FieldFill.INSERT) public LocalDateTime createdAt;
}
