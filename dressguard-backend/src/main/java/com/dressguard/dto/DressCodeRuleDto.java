package com.dressguard.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DressCodeRuleDto {
    private Long id;

    @NotBlank(message = "Rule Name is required")
    private String ruleName;

    @NotBlank(message = "Department is required")
    private String department;

    @NotBlank(message = "Required shirt type is mandatory")
    private String requiredShirtType;

    @NotBlank(message = "Required trouser type is mandatory")
    private String requiredTrouserType;

    @NotBlank(message = "Required footwear is mandatory")
    private String requiredFootwear;

    @Builder.Default
    private Boolean idCardMandatory = true;

    @NotBlank(message = "Uniform colors are required")
    private String uniformColors;

    private String permittedAccessories;

    @Builder.Default
    private Boolean isActive = true;
}

