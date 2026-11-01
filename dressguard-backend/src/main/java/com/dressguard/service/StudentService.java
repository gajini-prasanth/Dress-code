package com.dressguard.service;

import com.dressguard.dto.StudentDto;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.web.multipart.MultipartFile;

public interface StudentService {
    StudentDto createStudent(StudentDto studentDto, MultipartFile image);
    StudentDto updateStudent(Long id, StudentDto studentDto, MultipartFile image);
    void deleteStudent(Long id);
    StudentDto getStudentById(Long id);
    StudentDto getStudentByRegisterNumber(String registerNumber);
    Page<StudentDto> getAllStudents(Pageable pageable);
    Page<StudentDto> searchStudents(String query, Pageable pageable);
    String uploadProfileImage(Long id, MultipartFile file);
}

