package com.dressguard.service;

import com.dressguard.dto.DetectionResponseDto;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

public interface DetectionService {
    DetectionResponseDto analyzeStudentImage(Long studentId, String studentName, String department, String year, MultipartFile image, String username);
    DetectionResponseDto getDetectionById(Long id);
    List<DetectionResponseDto> getDetectionsByStudentId(Long studentId);
    Page<DetectionResponseDto> getAllDetections(Pageable pageable);
}

