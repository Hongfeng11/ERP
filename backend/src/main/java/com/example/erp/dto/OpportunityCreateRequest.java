package com.example.erp.dto;

import jakarta.validation.constraints.*;
import java.math.BigDecimal;
import java.time.LocalDate;

public record OpportunityCreateRequest(
    @NotBlank @Size(max=200) String name,
    @NotNull @Positive Long partnerId,
    @NotNull @DecimalMin("0.01") @Digits(integer=16, fraction=2) BigDecimal amount,
    LocalDate expectedCloseDate
) { }
