package com.example.erp.dto;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;
import java.time.LocalDate;
public record ContractCreateRequest(@NotBlank String name,@NotNull Long partnerId,@NotNull @DecimalMin(value="0.01") BigDecimal amount,@NotNull LocalDate signDate) { }
