package com.example.erp.common;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.web.bind.MissingRequestHeaderException;
import org.springframework.http.converter.HttpMessageNotReadableException;

@RestControllerAdvice
public class ApiExceptionHandler {
    @ExceptionHandler(BusinessException.class)
    ResponseEntity<ApiResponse<Void>> business(BusinessException e, HttpServletRequest req) { return ResponseEntity.status(e.getStatus()).body(ApiResponse.error(e.getCode(),e.getMessage(),trace(req))); }
    @ExceptionHandler(MethodArgumentNotValidException.class)
    ResponseEntity<ApiResponse<Void>> validation(MethodArgumentNotValidException e,HttpServletRequest req) {
        FieldError f=e.getBindingResult().getFieldErrors().stream().findFirst().orElse(null);
        return ResponseEntity.badRequest().body(ApiResponse.error(40001,f==null?"参数校验失败":f.getDefaultMessage(),trace(req)));
    }
    @ExceptionHandler(AccessDeniedException.class)
    ResponseEntity<ApiResponse<Void>> denied(AccessDeniedException e,HttpServletRequest req) { return ResponseEntity.status(403).body(ApiResponse.error(40301,"无权限",trace(req))); }
    @ExceptionHandler({MissingRequestHeaderException.class,HttpMessageNotReadableException.class})
    ResponseEntity<ApiResponse<Void>> badRequest(Exception e,HttpServletRequest req) { return ResponseEntity.badRequest().body(ApiResponse.error(40001,"请求参数或必需请求头无效",trace(req))); }
    @ExceptionHandler(Exception.class)
    ResponseEntity<ApiResponse<Void>> unexpected(Exception e,HttpServletRequest req) { return ResponseEntity.status(500).body(ApiResponse.error(50000,"服务器内部错误",trace(req))); }
    private String trace(HttpServletRequest r) { return (String)r.getAttribute(TraceIdFilter.ATTRIBUTE); }
}
