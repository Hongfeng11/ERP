package com.example.erp.entity;
import com.baomidou.mybatisplus.annotation.*;
import java.math.BigDecimal;
@TableName("stock_items") public class StockItem { @TableId(type=IdType.AUTO) public Long id; public String sku; public String name; public BigDecimal quantity; public String warehouse; }
