package com.dressguard.service;

import com.dressguard.dto.ViolationDto;
import com.dressguard.dto.ViolationReviewRequest;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

public interface ViolationService {
    Page<ViolationDto> getViolations(String status, Pageable pageable);
    ViolationDto getViolationById(Long id);
    ViolationDto reviewViolation(Long id, ViolationReviewRequest request, String reviewerUsername);
}

