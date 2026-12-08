package com.example.erp.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.example.erp.common.*;
import com.example.erp.dto.PartnerCreateRequest;
import com.example.erp.entity.BusinessPartner;
import com.example.erp.mapper.PartnerMapper;
import com.example.erp.service.*;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

@RestController @RequestMapping("/api/v1/partners")
public class PartnerController {
    private final PartnerMapper partners;private final CurrentActor actor;private final AuditService audit;
    public PartnerController(PartnerMapper p,CurrentActor a,AuditService l){partners=p;actor=a;audit=l;}
    @GetMapping public ApiResponse<?> list(HttpServletRequest r){return ApiResponse.ok(partners.selectList(new QueryWrapper<BusinessPartner>().orderByDesc("created_at")),trace(r));}
    @GetMapping("/{id}") public ApiResponse<?> get(@PathVariable Long id,HttpServletRequest r){BusinessPartner p=partners.selectById(id);if(p==null)throw BusinessException.conflict("客商不存在");return ApiResponse.ok(p,trace(r));}
    @PostMapping @PreAuthorize("hasRole('ADMIN')") @Transactional public ApiResponse<?> create(@Valid @RequestBody PartnerCreateRequest b,HttpServletRequest r){var who=actor.employee();var p=new BusinessPartner();p.code="BP-"+java.util.UUID.randomUUID().toString().substring(0,8).toUpperCase();p.name=b.name();p.partnerType=b.partnerType();p.contactName=b.contactName();p.phone=b.phone();p.status="ACTIVE";partners.insert(p);audit.record(who.id,"CREATE","PARTNER",p.id,"创建客商");return ApiResponse.ok(p,trace(r));}
    private String trace(HttpServletRequest r){return (String)r.getAttribute(TraceIdFilter.ATTRIBUTE);}
}
