package com.example.erp.service;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.example.erp.common.BusinessException;
import com.example.erp.domain.ContractStatus;
import com.example.erp.dto.ContractCreateRequest;
import com.example.erp.entity.*;
import com.example.erp.mapper.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.util.Map;
import java.util.UUID;

@Service
public class ContractService {
    private final ContractMapper contracts; private final PartnerMapper partners; private final CurrentActor actor; private final AuditService audit; private final IdempotencyMapper keys;
    public ContractService(ContractMapper c,PartnerMapper p,CurrentActor a,AuditService audit,IdempotencyMapper keys) { contracts=c;partners=p;actor=a;this.audit=audit;this.keys=keys; }
    public Page<ErpContract> list(long page,long size) { return contracts.selectPage(Page.of(page,size),new QueryWrapper<ErpContract>().orderByDesc("created_at")); }
    public ErpContract get(long id) { ErpContract c=contracts.selectById(id); if(c==null) throw BusinessException.conflict("合同不存在"); return c; }
    @Transactional public ErpContract create(ContractCreateRequest req) {
        Employee who=actor.employee(); if(partners.selectById(req.partnerId())==null) throw BusinessException.conflict("客商不存在");
        ErpContract c=new ErpContract(); c.contractNo="HT-"+UUID.randomUUID().toString().substring(0,8).toUpperCase(); c.name=req.name(); c.partnerId=req.partnerId(); c.amount=req.amount(); c.invoicedAmount=BigDecimal.ZERO; c.status=ContractStatus.DRAFT; c.createdBy=who.id; c.signDate=req.signDate(); contracts.insert(c); audit.record(who.id,"CREATE","CONTRACT",c.id,"新建合同草稿"); return c;
    }
    @Transactional public ErpContract submit(long id,String key) {
        Employee who=actor.employee(); ErpContract duplicate=repeat(key,who.id,"CONTRACT_SUBMIT"); if(duplicate!=null)return duplicate;
        ErpContract c=get(id); transition(c,ContractStatus.PENDING_APPROVAL,null); remember(key,who.id,"CONTRACT_SUBMIT",id); audit.record(who.id,"SUBMIT","CONTRACT",id,"提交合同审批"); return c;
    }
    @Transactional public ErpContract approve(long id,boolean approved,String key) {
        Employee who=actor.employee(); ErpContract duplicate=repeat(key,who.id,"CONTRACT_APPROVE"); if(duplicate!=null)return duplicate;
        ErpContract c=get(id);
        if(c.createdBy!=null&&c.createdBy.equals(who.id)) throw BusinessException.separation("不能审批自己创建的合同");
        transition(c,approved?ContractStatus.APPROVED:ContractStatus.REJECTED,who.id); remember(key,who.id,"CONTRACT_APPROVE",id); audit.record(who.id,approved?"APPROVE":"REJECT","CONTRACT",id,"合同审批"); return c;
    }
    private void transition(ErpContract c,ContractStatus next,Long approver) {
        ContractStatus previous=c.status;
        if(!previous.canTransitionTo(next)) throw BusinessException.conflict("合同状态不允许从 "+previous+" 变更为 "+next);
        if(contracts.transitionStatus(c.id,previous.name(),next.name(),approver)==0) throw BusinessException.conflict("合同状态已被其他操作更新，请刷新后重试");
        c.status=next;c.approvedBy=approver;
    }
    private ErpContract repeat(String key,Long actorId,String op) {
        IdempotencyRecord prior=keys.selectOne(new QueryWrapper<IdempotencyRecord>().eq("idempotency_key",key)); if(prior==null)return null;
        if(!prior.actorId.equals(actorId)||!prior.operation.equals(op)) throw BusinessException.conflict("Idempotency-Key 已用于其他请求"); return get(prior.entityId);
    }
    private void remember(String key,Long actorId,String op,Long entityId) { IdempotencyRecord r=new IdempotencyRecord();r.idempotencyKey=key;r.actorId=actorId;r.operation=op;r.entityId=entityId;keys.insert(r); }
}
