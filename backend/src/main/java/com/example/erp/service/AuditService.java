package com.example.erp.service;

import com.example.erp.entity.AuditLog;
import com.example.erp.mapper.AuditMapper;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.stereotype.Service;
import com.example.erp.common.TraceIdFilter;

@Service
public class AuditService {
    private final AuditMapper mapper; private final HttpServletRequest request;
    public AuditService(AuditMapper mapper,HttpServletRequest request) { this.mapper=mapper; this.request=request; }
    public void record(Long actor,String action,String type,Long id,String details) {
        AuditLog log=new AuditLog(); log.actorId=actor; log.action=action; log.entityType=type; log.entityId=id; log.details=details; log.traceId=(String)request.getAttribute(TraceIdFilter.ATTRIBUTE); mapper.insert(log);
    }
}
