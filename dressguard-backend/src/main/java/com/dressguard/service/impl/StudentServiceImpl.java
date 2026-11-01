package com.dressguard.service.impl;

import com.dressguard.dto.StudentDto;
import com.dressguard.entity.Student;
import com.dressguard.exception.BadRequestException;
import com.dressguard.exception.ResourceNotFoundException;
import com.dressguard.repository.StudentRepository;
import com.dressguard.service.StudentService;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class StudentServiceImpl implements StudentService {

    private final StudentRepository studentRepository;

    @Value("${dressguard.storage.profile-dir}")
    private String profileDir;

    @Override
    @Transactional
    public StudentDto createStudent(StudentDto dto, MultipartFile image) {
        if (studentRepository.existsByStudentId(dto.getStudentId())) {
            throw new BadRequestException("Student ID already exists: " + dto.getStudentId());
        }
        if (studentRepository.existsByRegisterNumber(dto.getRegisterNumber())) {
            throw new BadRequestException("Register number already exists: " + dto.getRegisterNumber());
        }

        String imagePath = null;
        if (image != null && !image.isEmpty()) {
            imagePath = storeFile(image, profileDir);
        }

        Student student = Student.builder()
                .studentId(dto.getStudentId())
                .registerNumber(dto.getRegisterNumber())
                .fullName(dto.getFullName())
                .className(dto.getClassName())
                .department(dto.getDepartment())
                .section(dto.getSection())
                .profileImage(imagePath)
                .status("ACTIVE")
                .build();

        return mapToDto(studentRepository.save(student));
    }

    @Override
    @Transactional
    public StudentDto updateStudent(Long id, StudentDto dto, MultipartFile image) {
        Student student = studentRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Student not found with ID: " + id));

        student.setFullName(dto.getFullName());
        student.setClassName(dto.getClassName());
        student.setDepartment(dto.getDepartment());
        student.setSection(dto.getSection());
        if (dto.getStatus() != null) {
            student.setStatus(dto.getStatus());
        }

        if (image != null && !image.isEmpty()) {
            String imagePath = storeFile(image, profileDir);
            student.setProfileImage(imagePath);
        }

        return mapToDto(studentRepository.save(student));
    }

    @Override
    @Transactional
    public void deleteStudent(Long id) {
        Student student = studentRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Student not found with ID: " + id));
        studentRepository.delete(student);
    }

    @Override
    public StudentDto getStudentById(Long id) {
        Student student = studentRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Student not found with ID: " + id));
        return mapToDto(student);
    }

    @Override
    public StudentDto getStudentByRegisterNumber(String registerNumber) {
        Student student = studentRepository.findByRegisterNumber(registerNumber)
                .orElseThrow(() -> new ResourceNotFoundException("Student not found with Register Number: " + registerNumber));
        return mapToDto(student);
    }

    @Override
    public Page<StudentDto> getAllStudents(Pageable pageable) {
        return studentRepository.findAll(pageable).map(this::mapToDto);
    }

    @Override
    public Page<StudentDto> searchStudents(String query, Pageable pageable) {
        if (query == null || query.trim().isEmpty()) {
            return getAllStudents(pageable);
        }
        return studentRepository.searchStudents(query, pageable).map(this::mapToDto);
    }

    @Override
    @Transactional
    public String uploadProfileImage(Long id, MultipartFile file) {
        Student student = studentRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Student not found with ID: " + id));
        String path = storeFile(file, profileDir);
        student.setProfileImage(path);
        studentRepository.save(student);
        return path;
    }

    private String storeFile(MultipartFile file, String subDir) {
        try {
            File dir = new File(subDir);
            if (!dir.exists()) {
                dir.mkdirs();
            }
            String filename = UUID.randomUUID().toString() + "_" + file.getOriginalFilename().replaceAll("\\s+", "_");
            Path targetLocation = Paths.get(subDir).resolve(filename);
            Files.copy(file.getInputStream(), targetLocation, StandardCopyOption.REPLACE_EXISTING);
            return subDir + "/" + filename;
        } catch (IOException ex) {
            throw new RuntimeException("Could not store file. Please try again!", ex);
        }
    }

    private StudentDto mapToDto(Student student) {
        return StudentDto.builder()
                .id(student.getId())
                .studentId(student.getStudentId())
                .registerNumber(student.getRegisterNumber())
                .fullName(student.getFullName())
                .className(student.getClassName())
                .department(student.getDepartment())
                .section(student.getSection())
                .profileImage(student.getProfileImage())
                .status(student.getStatus())
                .build();
    }
}

