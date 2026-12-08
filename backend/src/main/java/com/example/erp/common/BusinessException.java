package com.example.erp.common;

import org.springframework.http.HttpStatus;

public class BusinessException extends RuntimeException {
    private final int code;
    private final HttpStatus status;
    public BusinessException(int code, String message, HttpStatus status) { super(message); this.code=code; this.status=status; }
    public int getCode() { return code; }
    public HttpStatus getStatus() { return status; }
    public static BusinessException forbidden(String message) { return new BusinessException(40301,message,HttpStatus.FORBIDDEN); }
    public static BusinessException separation(String message) { return new BusinessException(40302,message,HttpStatus.FORBIDDEN); }
    public static BusinessException conflict(String message) { return new BusinessException(40901,message,HttpStatus.CONFLICT); }
    public static BusinessException exceeded(String message) { return new BusinessException(40902,message,HttpStatus.CONFLICT); }
}
