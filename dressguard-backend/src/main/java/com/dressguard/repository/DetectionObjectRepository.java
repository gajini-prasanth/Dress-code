package com.dressguard.repository;

import com.dressguard.entity.DetectionObject;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface DetectionObjectRepository extends JpaRepository<DetectionObject, Long> {
    List<DetectionObject> findByDetectionRecordId(Long detectionRecordId);
}

