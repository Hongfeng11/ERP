package com.example.erp.controller;
import com.example.erp.common.*;import com.example.erp.dto.InvoiceRequest;import com.example.erp.service.InventoryService;import jakarta.servlet.http.HttpServletRequest;import jakarta.validation.Valid;import org.springframework.web.bind.annotation.*;
@RestController @RequestMapping("/api/v1/contracts/{contractId}/invoices") public class InvoiceController {
 private final InventoryService service;public InvoiceController(InventoryService s){service=s;}
 @PostMapping public ApiResponse<?> create(@PathVariable long contractId,@Valid @RequestBody InvoiceRequest body,HttpServletRequest r){return ApiResponse.ok(service.invoice(contractId,body),trace(r));}
 private String trace(HttpServletRequest r){return (String)r.getAttribute(TraceIdFilter.ATTRIBUTE);}
}
