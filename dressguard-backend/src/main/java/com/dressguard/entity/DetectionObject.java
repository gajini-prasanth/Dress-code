package com.dressguard.entity;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "detection_objects")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class DetectionObject {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "detection_record_id", nullable = false)
    private DetectionRecord detectionRecord;

    @Column(nullable = false, length = 100)
    private String className; // uniform_shirt, uniform_trouser, id_card, slippers, etc.

    @Column(nullable = false)
    private Double confidence;

    @Column(nullable = false, length = 50)
    private String status; // DETECTED, NOT_DETECTED, UNCERTAIN

    private Double bboxX1;
    private Double bboxY1;
    private Double bboxX2;
    private Double bboxY2;
}

