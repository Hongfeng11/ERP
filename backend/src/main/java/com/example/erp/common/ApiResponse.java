package com.example.erp.common;

public record ApiResponse<T>(int code, String message, T data, String traceId) {
    public static <T> ApiResponse<T> ok(T data, String traceId) { return new ApiResponse<>(0, "成功", data, traceId); }
    public static ApiResponse<Void> error(int code, String message, String traceId) { return new ApiResponse<>(code, message, null, traceId); }
}
