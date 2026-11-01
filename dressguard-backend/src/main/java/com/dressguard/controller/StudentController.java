package com.dressguard.controller;

import com.dressguard.dto.ApiResponse;
import com.dressguard.dto.StudentDto;
import com.dressguard.service.StudentService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/students")
@RequiredArgsConstructor
public class StudentController {

    private final StudentService studentService;

    @PostMapping(consumes = { MediaType.MULTIPART_FORM_DATA_VALUE })
    public ResponseEntity<ApiResponse<StudentDto>> createStudent(
            @Valid @RequestPart("student") StudentDto studentDto,
            @RequestPart(value = "image", required = false) MultipartFile image
    ) {
        StudentDto created = studentService.createStudent(studentDto, image);
        return ResponseEntity.ok(ApiResponse.ok("Student created successfully", created));
    }

    @GetMapping
    public ResponseEntity<ApiResponse<Page<StudentDto>>> getStudents(
            @RequestParam(value = "query", required = false) String query,
            Pageable pageable
    ) {
        Page<StudentDto> students = studentService.searchStudents(query, pageable);
        return ResponseEntity.ok(ApiResponse.ok("Students retrieved successfully", students));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<StudentDto>> getStudentById(@PathVariable Long id) {
        StudentDto student = studentService.getStudentById(id);
        return ResponseEntity.ok(ApiResponse.ok("Student retrieved successfully", student));
    }

    @PutMapping(value = "/{id}", consumes = { MediaType.MULTIPART_FORM_DATA_VALUE })
    public ResponseEntity<ApiResponse<StudentDto>> updateStudent(
            @PathVariable Long id,
            @Valid @RequestPart("student") StudentDto studentDto,
            @RequestPart(value = "image", required = false) MultipartFile image
    ) {
        StudentDto updated = studentService.updateStudent(id, studentDto, image);
        return ResponseEntity.ok(ApiResponse.ok("Student updated successfully", updated));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteStudent(@PathVariable Long id) {
        studentService.deleteStudent(id);
        return ResponseEntity.ok(ApiResponse.ok("Student deleted successfully", null));
    }
}

