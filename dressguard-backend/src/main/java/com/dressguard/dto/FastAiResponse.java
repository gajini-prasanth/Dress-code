package com.dressguard.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class FastAiResponse {
    private boolean success;
    private String image_id;
    private String overall_status; // COMPLIANT, POTENTIAL_VIOLATION, REQUIRES_REVIEW
    private Double confidence;
    private Boolean is_demo_mode;
    private List<FastAiDetection> detections;
    private String annotated_image;
    private String message;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class FastAiDetection {
        private String class_name;
        private Double confidence;
        private String status; // DETECTED, NOT_DETECTED, UNCERTAIN
        private List<Double> bbox; // [x1, y1, x2, y2]
    }
}

