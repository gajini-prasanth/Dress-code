package com.dressguard.repository;

import com.dressguard.entity.ViolationReview;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ViolationReviewRepository extends JpaRepository<ViolationReview, Long> {
    List<ViolationReview> findByViolationId(Long violationId);
}

