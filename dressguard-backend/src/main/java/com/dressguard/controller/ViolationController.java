package com.dressguard.controller;

import com.dressguard.dto.ApiResponse;
import com.dressguard.dto.ViolationDto;
import com.dressguard.dto.ViolationReviewRequest;
import com.dressguard.service.ViolationService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/violations")
@RequiredArgsConstructor
public class ViolationController {

    private final ViolationService violationService;

    @GetMapping
    public ResponseEntity<ApiResponse<Page<ViolationDto>>> getViolations(
            @RequestParam(value = "status", required = false) String status,
            Pageable pageable
    ) {
        Page<ViolationDto> page = violationService.getViolations(status, pageable);
        return ResponseEntity.ok(ApiResponse.ok("Violations retrieved", page));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<ViolationDto>> getViolationById(@PathVariable Long id) {
        ViolationDto dto = violationService.getViolationById(id);
        return ResponseEntity.ok(ApiResponse.ok("Violation retrieved", dto));
    }

    @PutMapping("/{id}/review")
    public ResponseEntity<ApiResponse<ViolationDto>> reviewViolation(
            @PathVariable Long id,
            @Valid @RequestBody ViolationReviewRequest request,
            Authentication authentication
    ) {
        String reviewerUsername = authentication.getName();
        ViolationDto reviewed = violationService.reviewViolation(id, request, reviewerUsername);
        return ResponseEntity.ok(ApiResponse.ok("Violation review saved", reviewed));
    }
}

