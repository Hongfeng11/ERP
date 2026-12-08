package com.example.erp.controller;
import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;import com.example.erp.common.*;import com.example.erp.dto.OutboundRequest;import com.example.erp.entity.StockItem;import com.example.erp.mapper.StockMapper;import com.example.erp.service.InventoryService;import jakarta.servlet.http.HttpServletRequest;import jakarta.validation.Valid;import org.springframework.web.bind.annotation.*;
@RestController @RequestMapping("/api/v1/inventory") public class InventoryController {
 private final InventoryService service;private final StockMapper stock;public InventoryController(InventoryService s,StockMapper m){service=s;stock=m;}
 @GetMapping public ApiResponse<?> list(HttpServletRequest r){return ApiResponse.ok(stock.selectList(new QueryWrapper<StockItem>().orderByAsc("sku")),trace(r));}
 @PostMapping("/{id}/outbound") public ApiResponse<?> outbound(@PathVariable long id,@Valid @RequestBody OutboundRequest body,HttpServletRequest r){return ApiResponse.ok(service.outbound(id,body),trace(r));}
 private String trace(HttpServletRequest r){return (String)r.getAttribute(TraceIdFilter.ATTRIBUTE);}
}
