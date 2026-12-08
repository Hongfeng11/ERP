package com.example.erp.controller;

import com.example.erp.common.*;
import com.example.erp.dto.*;
import com.example.erp.service.ContractService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;
import org.springframework.security.access.prepost.PreAuthorize;

@RestController @RequestMapping("/api/v1/contracts")
public class ContractController {
    private final ContractService service;
    public ContractController(ContractService service){this.service=service;}
    @GetMapping public ApiResponse<?> list(@RequestParam(defaultValue="1") long page,@RequestParam(defaultValue="20") long size,HttpServletRequest r){return ApiResponse.ok(service.list(Math.max(1,page),Math.min(100,Math.max(1,size))),trace(r));}
    @GetMapping("/{id}") public ApiResponse<?> get(@PathVariable long id,HttpServletRequest r){return ApiResponse.ok(service.get(id),trace(r));}
    @PostMapping public ApiResponse<?> create(@Valid @RequestBody ContractCreateRequest b,HttpServletRequest r){return ApiResponse.ok(service.create(b),trace(r));}
    @PostMapping("/{id}/submit") public ApiResponse<?> submit(@PathVariable long id,@RequestHeader("Idempotency-Key") String key,HttpServletRequest r){return ApiResponse.ok(service.submit(id,key),trace(r));}
    @PostMapping("/{id}/approve") @PreAuthorize("hasRole('ADMIN')") public ApiResponse<?> approve(@PathVariable long id,@RequestHeader("Idempotency-Key") String key,@RequestBody ApprovalRequest b,HttpServletRequest r){return ApiResponse.ok(service.approve(id,b.approved(),key),trace(r));}
    private String trace(HttpServletRequest r){return (String)r.getAttribute(TraceIdFilter.ATTRIBUTE);}
}
