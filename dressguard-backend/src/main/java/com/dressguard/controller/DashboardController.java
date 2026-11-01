package com.dressguard.controller;

import com.dressguard.dto.ApiResponse;
import com.dressguard.dto.DashboardSummaryDto;
import com.dressguard.dto.DetectionResponseDto;
import com.dressguard.service.DashboardService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/dashboard")
@RequiredArgsConstructor
public class DashboardController {

    private final DashboardService dashboardService;

    @GetMapping("/summary")
    public ResponseEntity<ApiResponse<DashboardSummaryDto>> getSummary() {
        DashboardSummaryDto summary = dashboardService.getDashboardSummary();
        return ResponseEntity.ok(ApiResponse.ok("Dashboard summary retrieved", summary));
    }

    @GetMapping("/recent-activity")
    public ResponseEntity<ApiResponse<List<DetectionResponseDto>>> getRecentActivity() {
        List<DetectionResponseDto> activity = dashboardService.getRecentActivity();
        return ResponseEntity.ok(ApiResponse.ok("Recent activity retrieved", activity));
    }
}

