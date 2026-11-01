package com.dressguard.service.impl;

import com.dressguard.dto.DetectionObjectDto;
import com.dressguard.dto.DetectionResponseDto;
import com.dressguard.dto.FastAiResponse;
import com.dressguard.dto.ViolationDto;
import com.dressguard.entity.*;
import com.dressguard.exception.BadRequestException;
import com.dressguard.exception.ResourceNotFoundException;
import com.dressguard.repository.*;
import com.dressguard.service.DetectionService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.RestTemplate;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class DetectionServiceImpl implements DetectionService {

    private final DetectionRecordRepository recordRepository;
    private final DetectionObjectRepository objectRepository;
    private final ViolationRepository violationRepository;
    private final StudentRepository studentRepository;
    private final UserRepository userRepository;
    private final RestTemplate restTemplate;
    private final DressCodeAnalyzer dressCodeAnalyzer;

    @Value("${dressguard.ai-service.base-url}")
    private String aiServiceBaseUrl;

    @Value("${dressguard.storage.upload-dir}")
    private String uploadDir;

    @Override
    @Transactional
    public DetectionResponseDto analyzeStudentImage(Long studentId, String studentName, String department, String year, MultipartFile image, String username) {
        if (image == null || image.isEmpty()) {
            throw new BadRequestException("Image file is mandatory for AI analysis");
        }

        Student student = null;
        if (studentId != null) {
            student = studentRepository.findById(studentId).orElse(null);
        } else if (studentName != null && !studentName.trim().isEmpty()) {
            // Auto-create or resolve student record from staff input
            String regNo = "REG" + System.currentTimeMillis() % 1000000;
            String stuId = "STU" + System.currentTimeMillis() % 1000000;
            student = Student.builder()
                    .studentId(stuId)
                    .registerNumber(regNo)
                    .fullName(studentName.trim())
                    .department(department != null && !department.trim().isEmpty() ? department.trim() : "General")
                    .className(year != null && !year.trim().isEmpty() ? year.trim() : "First Year")
                    .section("A")
                    .status("ACTIVE")
                    .build();
            student = studentRepository.save(student);
        }

        User user = userRepository.findByUsername(username).orElse(null);

        // 1. Store original image locally
        String originalPath = storeImage(image, uploadDir + "/originals");
        String detectionCode = "DET_" + System.currentTimeMillis();

        // 2. Call Python FastAPI microservice
        FastAiResponse aiResponse = callFastAiService(image);

        // 3. Create DetectionRecord
        DetectionRecord record = DetectionRecord.builder()
                .detectionCode(detectionCode)
                .student(student)
                .originalImagePath(originalPath)
                .annotatedImagePath(aiResponse.getAnnotated_image())
                .overallStatus(aiResponse.getOverall_status())
                .overallConfidence(aiResponse.getConfidence() != null ? aiResponse.getConfidence() : 0.0)
                .isDemoMode(Boolean.TRUE.equals(aiResponse.getIs_demo_mode()))
                .aiMessage(aiResponse.getMessage())
                .analyzedBy(user)
                .build();

        record = recordRepository.save(record);

        // 4. Save Detected Objects
        List<DetectionObject> objects = new ArrayList<>();
        if (aiResponse.getDetections() != null) {
            for (FastAiResponse.FastAiDetection det : aiResponse.getDetections()) {
                Double x1 = (det.getBbox() != null && det.getBbox().size() >= 4) ? det.getBbox().get(0) : null;
                Double y1 = (det.getBbox() != null && det.getBbox().size() >= 4) ? det.getBbox().get(1) : null;
                Double x2 = (det.getBbox() != null && det.getBbox().size() >= 4) ? det.getBbox().get(2) : null;
                Double y2 = (det.getBbox() != null && det.getBbox().size() >= 4) ? det.getBbox().get(3) : null;

                DetectionObject obj = DetectionObject.builder()
                        .detectionRecord(record)
                        .className(det.getClass_name())
                        .confidence(det.getConfidence())
                        .status(det.getStatus())
                        .bboxX1(x1)
                        .bboxY1(y1)
                        .bboxX2(x2)
                        .bboxY2(y2)
                        .build();
                objects.add(obj);
            }
            objectRepository.saveAll(objects);
            record.setDetectedObjects(objects);
        }

        // 5. If POTENTIAL_VIOLATION, record preliminary violation requiring Staff review
        List<Violation> violations = new ArrayList<>();
        if ("POTENTIAL_VIOLATION".equalsIgnoreCase(aiResponse.getOverall_status())) {
            // Determine violation type from missing or improper items
            String violType = determineViolationType(aiResponse);

            Violation violation = Violation.builder()
                    .violationCode("VIOL_" + System.currentTimeMillis())
                    .detectionRecord(record)
                    .student(student)
                    .violationType(violType)
                    .severity("MEDIUM")
                    .status("PENDING_REVIEW")
                    .build();

            violation = violationRepository.save(violation);
            violations.add(violation);
            record.setViolations(violations);
        }

        return mapToDto(record);
    }

    private String determineViolationType(FastAiResponse aiResponse) {
        if (aiResponse.getDetections() == null) return "UNIFORM_NON_COMPLIANCE";
        boolean idMissing = aiResponse.getDetections().stream()
                .anyMatch(d -> "id_card".equalsIgnoreCase(d.getClass_name()) && "NOT_DETECTED".equalsIgnoreCase(d.getStatus()));
        boolean shirtMissing = aiResponse.getDetections().stream()
                .anyMatch(d -> "uniform_shirt".equalsIgnoreCase(d.getClass_name()) && !"DETECTED".equalsIgnoreCase(d.getStatus()));
        
        if (idMissing && shirtMissing) return "MULTIPLE_DRESS_CODE_VIOLATIONS";
        if (idMissing) return "MISSING_ID_CARD";
        if (shirtMissing) return "NON_COMPLIANT_SHIRT";
        return "GENERAL_DRESS_CODE_VIOLATION";
    }

    private FastAiResponse callFastAiService(MultipartFile image) {
        try {
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.MULTIPART_FORM_DATA);

            ByteArrayResource fileResource = new ByteArrayResource(image.getBytes()) {
                @Override
                public String getFilename() {
                    return image.getOriginalFilename() != null ? image.getOriginalFilename() : "upload.jpg";
                }
            };

            MultiValueMap<String, Object> body = new LinkedMultiValueMap<>();
            body.add("file", fileResource);

            HttpEntity<MultiValueMap<String, Object>> requestEntity = new HttpEntity<>(body, headers);

            String url = aiServiceBaseUrl + "/api/v1/detection/analyze";
            ResponseEntity<FastAiResponse> response = restTemplate.postForEntity(url, requestEntity, FastAiResponse.class);

            if (response.getStatusCode().is2xxSuccessful() && response.getBody() != null) {
                return response.getBody();
            }
        } catch (Exception ex) {
            log.warn("FastAPI AI service call failed or unavailable ({}). Falling back to safe simulation mode.", ex.getMessage());
        }

        // Intelligent Fallback when FastAPI microservice is not running
        return dressCodeAnalyzer.analyzeImage(image);
    }

    private FastAiResponse generateSafeFallbackResponse() {
        FastAiResponse.FastAiDetection d1 = new FastAiResponse.FastAiDetection("uniform_shirt", 0.94, "DETECTED", Arrays.asList(50.0, 100.0, 350.0, 450.0));
        FastAiResponse.FastAiDetection d2 = new FastAiResponse.FastAiDetection("uniform_trouser", 0.89, "DETECTED", Arrays.asList(60.0, 450.0, 340.0, 800.0));
        FastAiResponse.FastAiDetection d3 = new FastAiResponse.FastAiDetection("id_card", 0.72, "DETECTED", Arrays.asList(180.0, 220.0, 220.0, 270.0));

        return FastAiResponse.builder()
                .success(true)
                .image_id("SIM_" + UUID.randomUUID().toString().substring(0, 8))
                .overall_status("COMPLIANT")
                .confidence(0.88)
                .is_demo_mode(true)
                .message("Simulated detection (FastAPI service offline / fallback mode)")
                .detections(Arrays.asList(d1, d2, d3))
                .annotated_image(null)
                .build();
    }

    @Override
    public DetectionResponseDto getDetectionById(Long id) {
        DetectionRecord record = recordRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Detection record not found with ID: " + id));
        return mapToDto(record);
    }

    @Override
    public List<DetectionResponseDto> getDetectionsByStudentId(Long studentId) {
        return recordRepository.findByStudentIdOrderByCreatedAtDesc(studentId)
                .stream()
                .map(this::mapToDto)
                .collect(Collectors.toList());
    }

    @Override
    public Page<DetectionResponseDto> getAllDetections(Pageable pageable) {
        return recordRepository.findAllByOrderByCreatedAtDesc(pageable).map(this::mapToDto);
    }

    private String storeImage(MultipartFile file, String dirPath) {
        try {
            File dir = new File(dirPath);
            if (!dir.exists()) dir.mkdirs();
            String filename = UUID.randomUUID().toString() + "_" + file.getOriginalFilename().replaceAll("\\s+", "_");
            Path targetLocation = Paths.get(dirPath).resolve(filename);
            Files.copy(file.getInputStream(), targetLocation, StandardCopyOption.REPLACE_EXISTING);
            return dirPath + "/" + filename;
        } catch (IOException ex) {
            throw new RuntimeException("Could not store image locally", ex);
        }
    }

    private DetectionResponseDto mapToDto(DetectionRecord record) {
        List<DetectionObjectDto> objDtos = record.getDetectedObjects() != null ?
                record.getDetectedObjects().stream().map(o -> DetectionObjectDto.builder()
                        .className(o.getClassName())
                        .confidence(o.getConfidence())
                        .status(o.getStatus())
                        .bboxX1(o.getBboxX1())
                        .bboxY1(o.getBboxY1())
                        .bboxX2(o.getBboxX2())
                        .bboxY2(o.getBboxY2())
                        .build()).collect(Collectors.toList()) : Collections.emptyList();

        List<ViolationDto> violDtos = record.getViolations() != null ?
                record.getViolations().stream().map(v -> ViolationDto.builder()
                        .id(v.getId())
                        .violationCode(v.getViolationCode())
                        .detectionRecordId(record.getId())
                        .studentId(record.getStudent() != null ? record.getStudent().getId() : null)
                        .studentName(record.getStudent() != null ? record.getStudent().getFullName() : "Unknown")
                        .studentRegisterNumber(record.getStudent() != null ? record.getStudent().getRegisterNumber() : "N/A")
                        .violationType(v.getViolationType())
                        .severity(v.getSeverity())
                        .status(v.getStatus())
                        .createdAt(v.getCreatedAt())
                        .originalImagePath(record.getOriginalImagePath())
                        .annotatedImagePath(record.getAnnotatedImagePath())
                        .build()).collect(Collectors.toList()) : Collections.emptyList();

        return DetectionResponseDto.builder()
                .id(record.getId())
                .detectionCode(record.getDetectionCode())
                .studentId(record.getStudent() != null ? record.getStudent().getId() : null)
                .studentName(record.getStudent() != null ? record.getStudent().getFullName() : "Unknown / Unassigned")
                .studentRegisterNumber(record.getStudent() != null ? record.getStudent().getRegisterNumber() : "N/A")
                .originalImagePath(record.getOriginalImagePath())
                .annotatedImagePath(record.getAnnotatedImagePath())
                .overallStatus(record.getOverallStatus())
                .overallConfidence(record.getOverallConfidence())
                .isDemoMode(record.getIsDemoMode())
                .aiMessage(record.getAiMessage())
                .createdAt(record.getCreatedAt())
                .detections(objDtos)
                .potentialViolations(violDtos)
                .build();
    }
}

