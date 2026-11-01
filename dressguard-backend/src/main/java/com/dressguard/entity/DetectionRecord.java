package com.dressguard.entity;

import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.CreationTimestamp;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "detection_records")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class DetectionRecord {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 50)
    private String detectionCode;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "student_id")
    private Student student;

    @Column(nullable = false)
    private String originalImagePath;

    private String annotatedImagePath;

    @Column(nullable = false, length = 50)
    private String overallStatus; // COMPLIANT, POTENTIAL_VIOLATION, REQUIRES_REVIEW, ANALYSIS_FAILED

    @Column(nullable = false)
    @Builder.Default
    private Double overallConfidence = 0.0;

    @Column(nullable = false)
    @Builder.Default
    private Boolean isDemoMode = false;

    @Column(columnDefinition = "TEXT")
    private String aiMessage;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "analyzed_by_user_id")
    private User analyzedBy;

    @CreationTimestamp
    @Column(nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @OneToMany(mappedBy = "detectionRecord", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<DetectionObject> detectedObjects = new ArrayList<>();

    @OneToMany(mappedBy = "detectionRecord", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<Violation> violations = new ArrayList<>();
}

