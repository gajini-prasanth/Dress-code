package com.dressguard.service;

import com.dressguard.dto.ComplianceReportDto;
import com.dressguard.dto.RegisterRequest;
import com.dressguard.dto.StaffUserDto;

import java.util.List;

public interface AdminService {
    StaffUserDto createStaff(RegisterRequest request);
    List<StaffUserDto> getAllStaff();
    void deleteStaff(Long staffId);
    ComplianceReportDto getComplianceReport();
}

