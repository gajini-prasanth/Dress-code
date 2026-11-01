package com.dressguard.controller;

import com.dressguard.dto.ApiResponse;
import com.dressguard.dto.ComplianceReportDto;
import com.dressguard.dto.RegisterRequest;
import com.dressguard.dto.StaffUserDto;
import com.dressguard.service.AdminService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/admin")
@RequiredArgsConstructor
@PreAuthorize("hasRole('ADMIN')")
public class AdminController {

    private final AdminService adminService;

    @PostMapping("/staff")
    public ResponseEntity<ApiResponse<StaffUserDto>> addStaff(@Valid @RequestBody RegisterRequest request) {
        StaffUserDto created = adminService.createStaff(request);
        return ResponseEntity.ok(ApiResponse.ok("Staff member created successfully", created));
    }

    @GetMapping("/staff")
    public ResponseEntity<ApiResponse<List<StaffUserDto>>> getAllStaff() {
        List<StaffUserDto> list = adminService.getAllStaff();
        return ResponseEntity.ok(ApiResponse.ok("Staff members retrieved successfully", list));
    }

    @DeleteMapping("/staff/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteStaff(@PathVariable Long id) {
        adminService.deleteStaff(id);
        return ResponseEntity.ok(ApiResponse.ok("Staff member deleted successfully", null));
    }

    @GetMapping("/reports/compliance")
    public ResponseEntity<ApiResponse<ComplianceReportDto>> getComplianceReport() {
        ComplianceReportDto report = adminService.getComplianceReport();
        return ResponseEntity.ok(ApiResponse.ok("Compliance report generated successfully", report));
    }
}

