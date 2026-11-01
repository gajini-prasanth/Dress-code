package com.dressguard.repository;

import com.dressguard.entity.Violation;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface ViolationRepository extends JpaRepository<Violation, Long> {
    Optional<Violation> findByViolationCode(String violationCode);
    List<Violation> findByStudentId(Long studentId);
    Page<Violation> findByStatusOrderByCreatedAtDesc(String status, Pageable pageable);
    Page<Violation> findAllByOrderByCreatedAtDesc(Pageable pageable);

    long countByStatus(String status);
}

