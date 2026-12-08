package com.example.erp.entity;

import com.baomidou.mybatisplus.annotation.*;
import java.time.LocalDateTime;

@TableName("audit_logs")
public class AuditLog {
    @TableId(type=IdType.AUTO) public Long id;
    public Long actorId;
    public String action;
    public String entityType;
    public Long entityId;
    public String details;
    public String traceId;
    @TableField(fill=FieldFill.INSERT) public LocalDateTime createdAt;
}
