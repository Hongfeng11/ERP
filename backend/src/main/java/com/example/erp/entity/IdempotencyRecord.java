package com.example.erp.entity;

import com.baomidou.mybatisplus.annotation.*;
import java.time.LocalDateTime;
@TableName("idempotency_records")
public class IdempotencyRecord {
    @TableId(type=IdType.AUTO) public Long id;
    public String idempotencyKey;
    public Long actorId;
    public String operation;
    public Long entityId;
    @TableField(fill=FieldFill.INSERT) public LocalDateTime createdAt;
}
