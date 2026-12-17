package com.example.erp.service;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.UpdateWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.example.erp.common.BusinessException;
import com.example.erp.domain.OpportunityStage;
import com.example.erp.dto.OpportunityCreateRequest;
import com.example.erp.entity.Opportunity;
import com.example.erp.mapper.OpportunityMapper;
import com.example.erp.mapper.PartnerMapper;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.UUID;

@Service
public class OpportunityService {
    private final OpportunityMapper opportunities;
    private final PartnerMapper partners;
    private final CurrentActor actor;
    private final AuditService audit;

    public OpportunityService(OpportunityMapper opportunities, PartnerMapper partners, CurrentActor actor, AuditService audit) {
        this.opportunities=opportunities; this.partners=partners; this.actor=actor; this.audit=audit;
    }
    public Page<Opportunity> list(long page, long size) {
        return opportunities.selectPage(Page.of(page,size),new QueryWrapper<Opportunity>().orderByDesc("created_at").orderByDesc("id"));
    }
    public Opportunity get(long id) {
        Opportunity result=opportunities.selectById(id);
        if(result==null) throw BusinessException.conflict("商机不存在");
        return result;
    }
    @Transactional public Opportunity create(OpportunityCreateRequest request) {
        var who=actor.employee();
        if(partners.selectById(request.partnerId())==null) throw BusinessException.conflict("客商不存在");
        if(request.amount()==null || request.amount().signum()<=0) throw BusinessException.conflict("商机金额必须大于 0");
        Opportunity opportunity=new Opportunity();
        opportunity.opportunityNo="OPP-"+UUID.randomUUID().toString().replace("-","").toUpperCase();
        opportunity.name=request.name().trim(); opportunity.partnerId=request.partnerId(); opportunity.amount=request.amount();
        opportunity.stage=OpportunityStage.NEW; opportunity.expectedCloseDate=request.expectedCloseDate(); opportunity.createdBy=who.id;
        opportunities.insert(opportunity);
        audit.record(who.id,"CREATE","OPPORTUNITY",opportunity.id,"创建商机");
        return get(opportunity.id);
    }
    @Transactional public Opportunity changeStage(long id, OpportunityStage stage) {
        var who=actor.employee();
        Opportunity existing=get(id);
        if(opportunities.update(null,new UpdateWrapper<Opportunity>().eq("id",id).set("stage",stage.name()))==0) throw BusinessException.conflict("商机不存在");
        audit.record(who.id,"UPDATE_STAGE","OPPORTUNITY",id,"阶段 "+existing.stage+" → "+stage);
        return get(id);
    }
}
