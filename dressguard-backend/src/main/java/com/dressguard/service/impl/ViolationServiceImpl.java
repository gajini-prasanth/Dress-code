package com.dressguard.service.impl;

import com.dressguard.dto.ViolationDto;
import com.dressguard.dto.ViolationReviewRequest;
import com.dressguard.entity.User;
import com.dressguard.entity.Violation;
import com.dressguard.entity.ViolationReview;
import com.dressguard.exception.BadRequestException;
import com.dressguard.exception.ResourceNotFoundException;
import com.dressguard.repository.UserRepository;
import com.dressguard.repository.ViolationRepository;
import com.dressguard.repository.ViolationReviewRepository;
import com.dressguard.service.ViolationService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class ViolationServiceImpl implements ViolationService {

    private final ViolationRepository violationRepository;
    private final ViolationReviewRepository reviewRepository;
    private final UserRepository userRepository;

    @Override
    public Page<ViolationDto> getViolations(String status, Pageable pageable) {
        if (status != null && !status.trim().isEmpty()) {
            return violationRepository.findByStatusOrderByCreatedAtDesc(status.toUpperCase(), pageable)
                    .map(this::mapToDto);
        }
        return violationRepository.findAllByOrderByCreatedAtDesc(pageable).map(this::mapToDto);
    }

    @Override
    public ViolationDto getViolationById(Long id) {
        Violation violation = violationRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Violation not found with ID: " + id));
        return mapToDto(violation);
    }

    @Override
    @Transactional
    public ViolationDto reviewViolation(Long id, ViolationReviewRequest request, String reviewerUsername) {
        Violation violation = violationRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Violation not found with ID: " + id));

        User reviewer = userRepository.findByUsername(reviewerUsername)
                .orElseThrow(() -> new ResourceNotFoundException("Staff user not found: " + reviewerUsername));

        String decision = request.getDecision().toUpperCase();
        if (!decision.equals("APPROVED") && !decision.equals("REJECTED")) {
            throw new BadRequestException("Decision must be either APPROVED or REJECTED");
        }

        violation.setStatus(decision);
        violationRepository.save(violation);

        ViolationReview review = ViolationReview.builder()
                .violation(violation)
                .reviewedBy(reviewer)
                .decision(decision)
                .staffRemarks(request.getStaffRemarks())
                .build();
        reviewRepository.save(review);

        return mapToDto(violation);
    }

    private ViolationDto mapToDto(Violation v) {
        return ViolationDto.builder()
                .id(v.getId())
                .violationCode(v.getViolationCode())
                .detectionRecordId(v.getDetectionRecord().getId())
                .studentId(v.getStudent() != null ? v.getStudent().getId() : null)
                .studentName(v.getStudent() != null ? v.getStudent().getFullName() : "Unknown")
                .studentRegisterNumber(v.getStudent() != null ? v.getStudent().getRegisterNumber() : "N/A")
                .violationType(v.getViolationType())
                .severity(v.getSeverity())
                .status(v.getStatus())
                .createdAt(v.getCreatedAt())
                .originalImagePath(v.getDetectionRecord().getOriginalImagePath())
                .annotatedImagePath(v.getDetectionRecord().getAnnotatedImagePath())
                .build();
    }
}

