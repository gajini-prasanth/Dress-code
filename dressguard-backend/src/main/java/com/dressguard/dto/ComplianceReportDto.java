package com.dressguard.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.Map;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ComplianceReportDto {
    private long totalScans;
    private long compliantCount;
    private long potentialViolationsCount;
    private long confirmedViolationsCount;
    private long rejectedFalsePositivesCount;
    private double overallComplianceRate; // percentage

    // Violations grouped by type (e.g. MISSING_ID_CARD: 5, CASUAL_ATTIRE: 3)
    private Map<String, Long> violationsByType;

    // Violations grouped by department
    private Map<String, Long> violationsByDepartment;
}

