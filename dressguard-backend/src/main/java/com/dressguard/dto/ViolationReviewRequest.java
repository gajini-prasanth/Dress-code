package com.dressguard.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class ViolationReviewRequest {
    @NotBlank(message = "Decision is required (APPROVED or REJECTED)")
    private String decision; // APPROVED or REJECTED

    private String staffRemarks;
}

