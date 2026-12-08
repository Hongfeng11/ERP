package com.example.erp.dto;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;
public record OutboundRequest(@NotNull @DecimalMin(value="0.01") BigDecimal quantity) { }
