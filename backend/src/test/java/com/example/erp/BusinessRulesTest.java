package com.example.erp;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.example.erp.common.BusinessException;
import com.example.erp.domain.ContractStatus;
import com.example.erp.dto.InvoiceRequest;
import com.example.erp.entity.Employee;
import com.example.erp.entity.ErpContract;
import com.example.erp.entity.InvoiceRecord;
import com.example.erp.mapper.*;
import com.example.erp.service.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.core.context.SecurityContextHolder;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class BusinessRulesTest {
    @Mock ContractMapper contracts;
    @Mock PartnerMapper partners;
    @Mock CurrentActor actor;
    @Mock AuditService audit;
    @Mock IdempotencyMapper keys;
    @Mock InvoiceMapper invoices;
    @Mock StockMapper stock;
    ContractService contractService;
    InventoryService inventoryService;
    Employee admin;

    @BeforeEach void setUp(){contractService=new ContractService(contracts,partners,actor,audit,keys);inventoryService=new InventoryService(contracts,invoices,stock,actor,audit);admin=new Employee();admin.id=1L;admin.username="admin";admin.role="ADMIN";when(actor.employee()).thenReturn(admin);}

    @Test void adminCannotApproveContractTheyCreated(){
        ErpContract contract=new ErpContract();contract.id=12L;contract.createdBy=admin.id;contract.status=ContractStatus.PENDING_APPROVAL;
        when(keys.selectOne(any(QueryWrapper.class))).thenReturn(null);when(contracts.selectById(12L)).thenReturn(contract);
        BusinessException error=assertThrows(BusinessException.class,()->contractService.approve(12L,true,"key-admin-self"));
        assertEquals(40302,error.getCode());verify(contracts,never()).transitionStatus(anyLong(),anyString(),anyString(),any());
    }

    @Test void invoiceOverContractTotalIsRejectedAtomically(){
        ErpContract contract=new ErpContract();contract.id=3L;contract.amount=new java.math.BigDecimal("100.00");contract.invoicedAmount=new java.math.BigDecimal("90.00");
        when(contracts.selectById(3L)).thenReturn(contract);when(contracts.addInvoiceIfWithinLimit(eq(3L),any())).thenReturn(0);
        BusinessException error=assertThrows(BusinessException.class,()->inventoryService.invoice(3L,new InvoiceRequest(new java.math.BigDecimal("20.00"))));
        assertEquals(40902,error.getCode());verify(invoices,never()).insert(any(InvoiceRecord.class));verify(audit,never()).record(any(),anyString(),anyString(),any(),anyString());
    }
}
