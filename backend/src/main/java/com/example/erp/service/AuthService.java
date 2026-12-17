package com.example.erp.service;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.example.erp.common.BusinessException;
import com.example.erp.config.JwtService;
import com.example.erp.dto.LoginRequest;
import com.example.erp.entity.Employee;
import com.example.erp.mapper.EmployeeMapper;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import java.util.Map;

@Service
public class AuthService {
    private final EmployeeMapper employees; private final PasswordEncoder encoder; private final JwtService jwt; private final AuditService audit;
    public AuthService(EmployeeMapper employees,PasswordEncoder encoder,JwtService jwt,AuditService audit) { this.employees=employees;this.encoder=encoder;this.jwt=jwt;this.audit=audit; }
    public Map<String,Object> login(LoginRequest req) {
        Employee e=employees.selectOne(new QueryWrapper<Employee>().eq("username",req.username()).eq("status","ACTIVE"));
        if(e==null||!encoder.matches(req.password(),e.passwordHash)) throw new BusinessException(40101,"用户名或密码错误",HttpStatus.UNAUTHORIZED);
        audit.record(e.id,"LOGIN","EMPLOYEE",e.id,"账号登录"); return Map.of("token",jwt.issue(e.id,e.username,e.role),"user",userView(e));
    }
    public Map<String,Object> me(Employee e) { return userView(e); }
    private Map<String,Object> userView(Employee e) { return Map.of("id",e.id,"username",e.username,"name",e.displayName,"role",e.role,"permissions",e.role.equals("ADMIN")?new String[]{"*"}:new String[]{"overview:read","opportunity:read","contract:read","project:read","partner:read","employee:read"}); }
}
