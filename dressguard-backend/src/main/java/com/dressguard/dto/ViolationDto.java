package com.dressguard.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ViolationDto {
    private Long id;
    private String violationCode;
    private Long detectionRecordId;
    private Long studentId;
    private String studentName;
    private String studentRegisterNumber;
    private String violationType;
    private String severity;
    private String status;
    private LocalDateTime createdAt;
    private String originalImagePath;
    private String annotatedImagePath;
}

