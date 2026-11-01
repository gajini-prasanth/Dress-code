package com.dressguard.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DetectionResponseDto {
    private Long id;
    private String detectionCode;
    private Long studentId;
    private String studentName;
    private String studentRegisterNumber;
    private String originalImagePath;
    private String annotatedImagePath;
    private String overallStatus;
    private Double overallConfidence;
    private Boolean isDemoMode;
    private String aiMessage;
    private LocalDateTime createdAt;
    private List<DetectionObjectDto> detections;
    private List<ViolationDto> potentialViolations;
}

