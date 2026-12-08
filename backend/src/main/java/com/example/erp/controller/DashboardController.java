package com.example.erp.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.example.erp.common.*;
import com.example.erp.entity.*;
import com.example.erp.mapper.*;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController @RequestMapping("/api/v1/dashboard")
public class DashboardController {
    private final ContractMapper contracts;private final ProjectMapper projects;private final EmployeeMapper employees;private final PartnerMapper partners;
    public DashboardController(ContractMapper c,ProjectMapper p,EmployeeMapper e,PartnerMapper b){contracts=c;projects=p;employees=e;partners=b;}
    @GetMapping public ApiResponse<?> summary(HttpServletRequest r){
        Map<String,Object> amount=contracts.selectMaps(new QueryWrapper<ErpContract>().select("COALESCE(SUM(amount),0) AS totalAmount","COALESCE(SUM(invoiced_amount),0) AS invoicedAmount")).getFirst();
        return ApiResponse.ok(Map.of("contractCount",contracts.selectCount(null),"projectCount",projects.selectCount(null),"employeeCount",employees.selectCount(null),"partnerCount",partners.selectCount(null),"contractAmount",amount.get("totalAmount"),"invoicedAmount",amount.get("invoicedAmount")),trace(r));
    }
    private String trace(HttpServletRequest r){return (String)r.getAttribute(TraceIdFilter.ATTRIBUTE);}
}
