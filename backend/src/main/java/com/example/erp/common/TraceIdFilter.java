package com.example.erp.common;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.web.filter.OncePerRequestFilter;
import java.io.IOException;
import java.util.UUID;

public class TraceIdFilter extends OncePerRequestFilter {
    public static final String ATTRIBUTE="traceId";
    @Override protected void doFilterInternal(HttpServletRequest req,HttpServletResponse res,FilterChain chain) throws ServletException,IOException {
        String supplied=req.getHeader("X-Trace-Id");
        String id=(supplied==null||!supplied.matches("[A-Za-z0-9._:-]{1,100}"))?UUID.randomUUID().toString():supplied;
        req.setAttribute(ATTRIBUTE,id); res.setHeader("X-Trace-Id",id); chain.doFilter(req,res);
    }
}
