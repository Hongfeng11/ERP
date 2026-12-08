package com.example.erp.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.example.erp.common.*;
import com.example.erp.entity.Employee;
import com.example.erp.mapper.EmployeeMapper;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController @RequestMapping("/api/v1/employees")
public class EmployeeController {
    private final EmployeeMapper employees;
    public EmployeeController(EmployeeMapper employees){this.employees=employees;}
    @GetMapping @PreAuthorize("hasRole('ADMIN')") public ApiResponse<?> list(HttpServletRequest req){return ApiResponse.ok(employees.selectList(new QueryWrapper<Employee>().select("id","username","display_name","role","status","created_at")),trace(req));}
    @GetMapping("/{id}") @PreAuthorize("hasRole('ADMIN')") public ApiResponse<?> get(@PathVariable Long id,HttpServletRequest req){Employee e=employees.selectById(id);if(e==null)throw BusinessException.conflict("员工不存在");e.passwordHash=null;return ApiResponse.ok(e,trace(req));}
    private String trace(HttpServletRequest r){return (String)r.getAttribute(TraceIdFilter.ATTRIBUTE);}
}
