package com.example.erp;

import com.example.erp.common.BusinessException;
import com.example.erp.domain.OpportunityStage;
import com.example.erp.dto.OpportunityCreateRequest;
import com.example.erp.entity.BusinessPartner;
import com.example.erp.entity.Employee;
import com.example.erp.entity.Opportunity;
import com.example.erp.mapper.OpportunityMapper;
import com.example.erp.mapper.PartnerMapper;
import com.example.erp.service.AuditService;
import com.example.erp.service.CurrentActor;
import com.example.erp.service.OpportunityService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import java.math.BigDecimal;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class OpportunityServiceTest {
    @Mock OpportunityMapper opportunities;
    @Mock PartnerMapper partners;
    @Mock CurrentActor actor;
    @Mock AuditService audit;
    OpportunityService service;
    Employee employee;

    @BeforeEach void setUp() {
        service=new OpportunityService(opportunities,partners,actor,audit);
        employee=new Employee(); employee.id=1L;
        when(actor.employee()).thenReturn(employee);
    }

    @Test void createsNewOpportunityAndWritesAudit() {
        when(partners.selectById(3L)).thenReturn(new BusinessPartner());
        when(opportunities.insert(any(Opportunity.class))).thenAnswer(call -> { Opportunity o=call.getArgument(0); o.id=7L; return 1; });
        Opportunity saved=new Opportunity(); saved.id=7L; saved.stage=OpportunityStage.NEW;
        when(opportunities.selectById(7L)).thenReturn(saved);
        var result=service.create(new OpportunityCreateRequest("商机",3L,new BigDecimal("99.00"),null));
        assertEquals(OpportunityStage.NEW,result.stage);
        verify(opportunities).insert(org.mockito.ArgumentMatchers.<Opportunity>argThat(o -> o.stage==OpportunityStage.NEW && o.createdBy.equals(1L) && o.amount.compareTo(new BigDecimal("99.00"))==0));
        verify(audit).record(eq(1L),eq("CREATE"),eq("OPPORTUNITY"),eq(7L),anyString());
    }

    @Test void rejectsMissingPartner() {
        when(partners.selectById(3L)).thenReturn(null);
        assertThrows(BusinessException.class,()->service.create(new OpportunityCreateRequest("商机",3L,BigDecimal.ONE,null)));
        verify(opportunities,never()).insert(any(Opportunity.class));
        verifyNoInteractions(audit);
    }

    @Test void rejectsNonPositiveAmount() {
        when(partners.selectById(3L)).thenReturn(new BusinessPartner());
        assertThrows(BusinessException.class,()->service.create(new OpportunityCreateRequest("商机",3L,BigDecimal.ZERO,null)));
        verify(opportunities,never()).insert(any(Opportunity.class));
        verifyNoInteractions(audit);
    }

    @Test void updatesStageAndWritesAudit() {
        Opportunity old=new Opportunity(); old.id=7L; old.stage=OpportunityStage.NEW;
        Opportunity updated=new Opportunity(); updated.id=7L; updated.stage=OpportunityStage.PROPOSAL;
        when(opportunities.selectById(7L)).thenReturn(old,updated);
        when(opportunities.update(isNull(),any())).thenReturn(1);
        assertEquals(OpportunityStage.PROPOSAL,service.changeStage(7L,OpportunityStage.PROPOSAL).stage);
        verify(audit).record(eq(1L),eq("UPDATE_STAGE"),eq("OPPORTUNITY"),eq(7L),contains("PROPOSAL"));
    }
}
