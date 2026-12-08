package com.example.erp.service;

import com.example.erp.common.BusinessException;
import com.example.erp.entity.Employee;
import com.example.erp.mapper.EmployeeMapper;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;

@Component
public class CurrentActor {
    private final EmployeeMapper employees;
    public CurrentActor(EmployeeMapper employees) { this.employees=employees; }
    public Employee employee() {
        var auth=SecurityContextHolder.getContext().getAuthentication();
        if(auth==null) throw new BusinessException(40101,"未登录",HttpStatus.UNAUTHORIZED);
        Employee e=employees.selectOne(new com.baomidou.mybatisplus.core.conditions.query.QueryWrapper<Employee>().eq("username",auth.getName()).eq("status","ACTIVE"));
        if(e==null) throw new BusinessException(40101,"账号不可用",HttpStatus.UNAUTHORIZED);
        return e;
    }
}
