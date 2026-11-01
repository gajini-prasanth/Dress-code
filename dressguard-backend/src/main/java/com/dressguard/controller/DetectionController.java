package com.dressguard.controller;

import com.dressguard.dto.ApiResponse;
import com.dressguard.dto.DetectionResponseDto;
import com.dressguard.service.DetectionService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequestMapping("/api/detections")
@RequiredArgsConstructor
public class DetectionController {

    private final DetectionService detectionService;

    @PostMapping(value = "/analyze", consumes = { MediaType.MULTIPART_FORM_DATA_VALUE })
    public ResponseEntity<ApiResponse<DetectionResponseDto>> analyzeImage(
            @RequestParam(value = "studentId", required = false) Long studentId,
            @RequestParam(value = "studentName", required = false) String studentName,
            @RequestParam(value = "department", required = false) String department,
            @RequestParam(value = "year", required = false) String year,
            @RequestPart("image") MultipartFile image,
            Authentication authentication
    ) {
        String username = authentication != null ? authentication.getName() : "anonymous";
        DetectionResponseDto result = detectionService.analyzeStudentImage(studentId, studentName, department, year, image, username);
        return ResponseEntity.ok(ApiResponse.ok("AI analysis completed successfully", result));
    }

    @GetMapping
    public ResponseEntity<ApiResponse<Page<DetectionResponseDto>>> getAllDetections(Pageable pageable) {
        Page<DetectionResponseDto> page = detectionService.getAllDetections(pageable);
        return ResponseEntity.ok(ApiResponse.ok("Detections retrieved successfully", page));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<DetectionResponseDto>> getDetectionById(@PathVariable Long id) {
        DetectionResponseDto dto = detectionService.getDetectionById(id);
        return ResponseEntity.ok(ApiResponse.ok("Detection retrieved successfully", dto));
    }

    @GetMapping("/student/{studentId}")
    public ResponseEntity<ApiResponse<List<DetectionResponseDto>>> getDetectionsByStudent(@PathVariable Long studentId) {
        List<DetectionResponseDto> list = detectionService.getDetectionsByStudentId(studentId);
        return ResponseEntity.ok(ApiResponse.ok("Student detections retrieved", list));
    }
}

