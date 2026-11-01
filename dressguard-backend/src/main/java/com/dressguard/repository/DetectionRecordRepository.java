package com.dressguard.repository;

import com.dressguard.entity.DetectionRecord;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface DetectionRecordRepository extends JpaRepository<DetectionRecord, Long> {
    Optional<DetectionRecord> findByDetectionCode(String detectionCode);
    List<DetectionRecord> findByStudentIdOrderByCreatedAtDesc(Long studentId);
    Page<DetectionRecord> findAllByOrderByCreatedAtDesc(Pageable pageable);
    
    long countByOverallStatus(String status);
}

