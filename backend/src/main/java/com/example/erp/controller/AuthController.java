package com.example.erp.controller;

import com.example.erp.common.*;
import com.example.erp.dto.LoginRequest;
import com.example.erp.service.*;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

@RestController @RequestMapping("/api/v1/auth")
public class AuthController {
    private final AuthService auth; private final CurrentActor actor;
    public AuthController(AuthService auth,CurrentActor actor){this.auth=auth;this.actor=actor;}
    @PostMapping("/login") public ApiResponse<?> login(@Valid @RequestBody LoginRequest body,HttpServletRequest req){return ApiResponse.ok(auth.login(body),trace(req));}
    @GetMapping("/me") public ApiResponse<?> me(HttpServletRequest req){return ApiResponse.ok(auth.me(actor.employee()),trace(req));}
    private String trace(HttpServletRequest r){return (String)r.getAttribute(TraceIdFilter.ATTRIBUTE);}
}
