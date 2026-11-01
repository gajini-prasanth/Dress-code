package com.dressguard.service.impl;

import com.dressguard.dto.DashboardSummaryDto;
import com.dressguard.dto.DetectionResponseDto;
import com.dressguard.repository.DetectionRecordRepository;
import com.dressguard.repository.StudentRepository;
import com.dressguard.repository.ViolationRepository;
import com.dressguard.service.DashboardService;
import com.dressguard.service.DetectionService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class DashboardServiceImpl implements DashboardService {

    private final StudentRepository studentRepository;
    private final DetectionRecordRepository detectionRecordRepository;
    private final ViolationRepository violationRepository;
    private final DetectionService detectionService;

    @Override
    public DashboardSummaryDto getDashboardSummary() {
        long totalStudents = studentRepository.count();
        long totalImagesAnalyzed = detectionRecordRepository.count();
        long compliantDetections = detectionRecordRepository.countByOverallStatus("COMPLIANT");
        long potentialViolations = detectionRecordRepository.countByOverallStatus("POTENTIAL_VIOLATION");
        long confirmedViolations = violationRepository.countByStatus("APPROVED");
        long pendingReviews = violationRepository.countByStatus("PENDING_REVIEW");

        List<DetectionResponseDto> recent = detectionService.getAllDetections(PageRequest.of(0, 5)).getContent();

        return DashboardSummaryDto.builder()
                .totalStudents(totalStudents)
                .totalImagesAnalyzed(totalImagesAnalyzed)
                .compliantDetections(compliantDetections)
                .potentialViolations(potentialViolations)
                .confirmedViolations(confirmedViolations)
                .pendingReviews(pendingReviews)
                .recentDetections(recent)
                .build();
    }

    @Override
    public List<DetectionResponseDto> getRecentActivity() {
        return detectionService.getAllDetections(PageRequest.of(0, 10)).getContent();
    }
}

