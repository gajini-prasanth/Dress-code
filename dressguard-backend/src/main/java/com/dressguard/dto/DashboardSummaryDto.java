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
public class DashboardSummaryDto {
    private long totalStudents;
    private long totalImagesAnalyzed;
    private long compliantDetections;
    private long potentialViolations;
    private long confirmedViolations;
    private long pendingReviews;
    private List<DetectionResponseDto> recentDetections;
}

