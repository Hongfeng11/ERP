package com.example.erp.dto;

import com.example.erp.domain.OpportunityStage;
import jakarta.validation.constraints.NotNull;

public record OpportunityStageRequest(@NotNull OpportunityStage stage) { }
