package com.example.erp.controller;

import com.example.erp.common.ApiResponse;
import com.example.erp.common.TraceIdFilter;
import com.example.erp.dto.OpportunityCreateRequest;
import com.example.erp.dto.OpportunityStageRequest;
import com.example.erp.service.OpportunityService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

@RestController @RequestMapping("/api/v1/opportunities")
public class OpportunityController {
    private final OpportunityService service;
    public OpportunityController(OpportunityService service) { this.service=service; }
    @GetMapping public ApiResponse<?> list(@RequestParam(defaultValue="1") long page,@RequestParam(defaultValue="20") long size,HttpServletRequest req) { return ApiResponse.ok(service.list(Math.max(1,page),Math.min(100,Math.max(1,size))),trace(req)); }
    @GetMapping("/{id}") public ApiResponse<?> get(@PathVariable long id,HttpServletRequest req) { return ApiResponse.ok(service.get(id),trace(req)); }
    @PostMapping public ApiResponse<?> create(@Valid @RequestBody OpportunityCreateRequest body,HttpServletRequest req) { return ApiResponse.ok(service.create(body),trace(req)); }
    @PutMapping("/{id}/stage") public ApiResponse<?> stage(@PathVariable long id,@Valid @RequestBody OpportunityStageRequest body,HttpServletRequest req) { return ApiResponse.ok(service.changeStage(id,body.stage()),trace(req)); }
    private String trace(HttpServletRequest req) { return (String)req.getAttribute(TraceIdFilter.ATTRIBUTE); }
}
