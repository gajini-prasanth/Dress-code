package com.dressguard.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DetectionObjectDto {
    private String className;
    private Double confidence;
    private String status; // DETECTED, NOT_DETECTED, UNCERTAIN
    private Double bboxX1;
    private Double bboxY1;
    private Double bboxX2;
    private Double bboxY2;
}

