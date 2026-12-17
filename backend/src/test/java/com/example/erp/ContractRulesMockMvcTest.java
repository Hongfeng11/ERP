package com.example.erp;

import com.example.erp.common.*;
import com.example.erp.controller.ContractController;
import com.example.erp.controller.InvoiceController;
import com.example.erp.dto.ApprovalRequest;
import com.example.erp.dto.InvoiceRequest;
import com.example.erp.entity.ErpContract;
import com.example.erp.service.ContractService;
import com.example.erp.service.InventoryService;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.context.annotation.Import;
import org.springframework.boot.SpringBootConfiguration;
import org.springframework.boot.autoconfigure.EnableAutoConfiguration;
import org.springframework.test.context.ContextConfiguration;
import org.springframework.http.HttpStatus;
import org.springframework.test.web.servlet.MockMvc;
import java.math.BigDecimal;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(controllers={ContractController.class,InvoiceController.class})
@AutoConfigureMockMvc(addFilters=false)
@ContextConfiguration(classes=ContractRulesMockMvcTest.TestApplication.class)
class ContractRulesMockMvcTest {
    @SpringBootConfiguration @EnableAutoConfiguration
    @Import({ContractController.class, InvoiceController.class, ApiExceptionHandler.class})
    static class TestApplication { }
    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;
    @MockBean ContractService contracts;
    @MockBean InventoryService inventory;

    @Test void approvalOfOwnContractReturnsSeparationCode() throws Exception {
        when(contracts.approve(eq(7L),eq(true),eq("approval-1"))).thenThrow(BusinessException.separation("不能审批自己创建的合同"));
        mvc.perform(post("/api/v1/contracts/7/approve").header("Idempotency-Key","approval-1").contentType("application/json").content(json.writeValueAsBytes(new ApprovalRequest(true,"ok"))))
            .andExpect(status().isForbidden()).andExpect(jsonPath("$.code").value(40302)).andExpect(jsonPath("$.message").value("不能审批自己创建的合同"));
    }

    @Test void invoiceAboveContractLimitReturnsExceededCode() throws Exception {
        when(inventory.invoice(eq(3L),any())).thenThrow(BusinessException.exceeded("累计开票金额不能超过合同总额"));
        mvc.perform(post("/api/v1/contracts/3/invoices").contentType("application/json").content(json.writeValueAsBytes(new InvoiceRequest(new BigDecimal("10.00")))))
            .andExpect(status().isConflict()).andExpect(jsonPath("$.code").value(40902)).andExpect(jsonPath("$.message").value("累计开票金额不能超过合同总额"));
    }
}
