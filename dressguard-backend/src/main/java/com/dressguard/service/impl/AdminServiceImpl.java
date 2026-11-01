package com.dressguard.service.impl;

import com.dressguard.dto.ComplianceReportDto;
import com.dressguard.dto.RegisterRequest;
import com.dressguard.dto.StaffUserDto;
import com.dressguard.entity.Role;
import com.dressguard.entity.User;
import com.dressguard.entity.Violation;
import com.dressguard.exception.BadRequestException;
import com.dressguard.exception.ResourceNotFoundException;
import com.dressguard.repository.*;
import com.dressguard.service.AdminService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class AdminServiceImpl implements AdminService {

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final PasswordEncoder passwordEncoder;
    private final DetectionRecordRepository detectionRecordRepository;
    private final ViolationRepository violationRepository;
    private final StudentRepository studentRepository;

    @Override
    @Transactional
    public StaffUserDto createStaff(RegisterRequest request) {
        if (userRepository.existsByUsername(request.getUsername())) {
            throw new BadRequestException("Username is already taken");
        }
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new BadRequestException("Email is already in use");
        }

        Role staffRole = roleRepository.findByName("ROLE_STAFF")
                .orElseGet(() -> roleRepository.save(Role.builder().name("ROLE_STAFF").build()));

        User staff = User.builder()
                .username(request.getUsername())
                .email(request.getEmail())
                .password(passwordEncoder.encode(request.getPassword()))
                .fullName(request.getFullName())
                .department(request.getDepartment() != null ? request.getDepartment() : "General")
                .role(staffRole)
                .status("ACTIVE")
                .build();

        User saved = userRepository.save(staff);

        return mapToDto(saved);
    }

    @Override
    public List<StaffUserDto> getAllStaff() {
        return userRepository.findAll().stream()
                .filter(u -> u.getRole() != null && "ROLE_STAFF".equalsIgnoreCase(u.getRole().getName()))
                .map(this::mapToDto)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional
    public void deleteStaff(Long staffId) {
        User staff = userRepository.findById(staffId)
                .orElseThrow(() -> new ResourceNotFoundException("Staff user not found with id: " + staffId));
        userRepository.delete(staff);
    }

    @Override
    public ComplianceReportDto getComplianceReport() {
        long totalScans = detectionRecordRepository.count();
        long compliant = detectionRecordRepository.countByOverallStatus("COMPLIANT");
        long potential = detectionRecordRepository.countByOverallStatus("POTENTIAL_VIOLATION");
        long confirmed = violationRepository.countByStatus("APPROVED");
        long rejected = violationRepository.countByStatus("REJECTED");

        double rate = totalScans > 0 ? ((double) compliant / totalScans) * 100.0 : 100.0;

        // Group violations by violationType
        List<Violation> allViolations = violationRepository.findAll();
        Map<String, Long> byType = new HashMap<>();
        Map<String, Long> byDept = new HashMap<>();

        for (Violation v : allViolations) {
            String type = v.getViolationType();
            byType.put(type, byType.getOrDefault(type, 0L) + 1);

            String dept = (v.getStudent() != null && v.getStudent().getDepartment() != null)
                    ? v.getStudent().getDepartment() : "Unassigned / General";
            byDept.put(dept, byDept.getOrDefault(dept, 0L) + 1);
        }

        return ComplianceReportDto.builder()
                .totalScans(totalScans)
                .compliantCount(compliant)
                .potentialViolationsCount(potential)
                .confirmedViolationsCount(confirmed)
                .rejectedFalsePositivesCount(rejected)
                .overallComplianceRate(Math.round(rate * 10.0) / 10.0)
                .violationsByType(byType)
                .violationsByDepartment(byDept)
                .build();
    }

    private StaffUserDto mapToDto(User u) {
        return StaffUserDto.builder()
                .id(u.getId())
                .username(u.getUsername())
                .email(u.getEmail())
                .fullName(u.getFullName())
                .department(u.getDepartment())
                .role(u.getRole().getName())
                .status(u.getStatus())
                .createdAt(u.getCreatedAt())
                .build();
    }
}

