package com.example.erp.dto;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;
public record InvoiceRequest(@NotNull @DecimalMin(value="0.01") BigDecimal amount) { }
