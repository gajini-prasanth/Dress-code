package com.dressguard.service;

import com.dressguard.dto.DashboardSummaryDto;
import com.dressguard.dto.DetectionResponseDto;

import java.util.List;

public interface DashboardService {
    DashboardSummaryDto getDashboardSummary();
    List<DetectionResponseDto> getRecentActivity();
}

