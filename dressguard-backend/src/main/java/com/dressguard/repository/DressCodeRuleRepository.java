package com.dressguard.repository;

import com.dressguard.entity.DressCodeRule;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface DressCodeRuleRepository extends JpaRepository<DressCodeRule, Long> {
    List<DressCodeRule> findByIsActiveTrue();
    Optional<DressCodeRule> findByDepartmentAndIsActiveTrue(String department);
}

