package com.example.erp.dto;
import jakarta.validation.constraints.NotBlank;
public record PartnerCreateRequest(@NotBlank String name,@NotBlank String partnerType,String contactName,String phone) { }
