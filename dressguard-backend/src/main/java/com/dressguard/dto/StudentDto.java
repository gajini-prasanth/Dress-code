package com.dressguard.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class StudentDto {
    private Long id;

    @NotBlank(message = "Student ID is required")
    private String studentId;

    @NotBlank(message = "Register Number is required")
    private String registerNumber;

    @NotBlank(message = "Full Name is required")
    private String fullName;

    @NotBlank(message = "Class is required")
    private String className;

    @NotBlank(message = "Department is required")
    private String department;

    @NotBlank(message = "Section is required")
    private String section;

    private String profileImage;
    private String status;
}

