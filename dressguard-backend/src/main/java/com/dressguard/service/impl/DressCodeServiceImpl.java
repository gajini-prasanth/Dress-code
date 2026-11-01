package com.dressguard.service.impl;

import com.dressguard.dto.DressCodeRuleDto;
import com.dressguard.entity.DressCodeRule;
import com.dressguard.exception.ResourceNotFoundException;
import com.dressguard.repository.DressCodeRuleRepository;
import com.dressguard.service.DressCodeService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class DressCodeServiceImpl implements DressCodeService {

    private final DressCodeRuleRepository ruleRepository;

    @Override
    public List<DressCodeRuleDto> getAllActiveRules() {
        return ruleRepository.findByIsActiveTrue()
                .stream()
                .map(this::mapToDto)
                .collect(Collectors.toList());
    }

    @Override
    public DressCodeRuleDto getRuleByDepartment(String department) {
        DressCodeRule rule = ruleRepository.findByDepartmentAndIsActiveTrue(department)
                .orElseGet(() -> ruleRepository.findAll().stream().findFirst()
                        .orElseThrow(() -> new ResourceNotFoundException("No dress code rules configured")));
        return mapToDto(rule);
    }

    @Override
    @Transactional
    public DressCodeRuleDto createRule(DressCodeRuleDto dto) {
        DressCodeRule rule = DressCodeRule.builder()
                .ruleName(dto.getRuleName())
                .department(dto.getDepartment())
                .requiredShirtType(dto.getRequiredShirtType())
                .requiredTrouserType(dto.getRequiredTrouserType())
                .requiredFootwear(dto.getRequiredFootwear())
                .idCardMandatory(dto.getIdCardMandatory() != null ? dto.getIdCardMandatory() : true)
                .uniformColors(dto.getUniformColors())
                .permittedAccessories(dto.getPermittedAccessories())
                .isActive(dto.getIsActive() != null ? dto.getIsActive() : true)
                .build();
        return mapToDto(ruleRepository.save(rule));
    }

    @Override
    @Transactional
    public DressCodeRuleDto updateRule(Long id, DressCodeRuleDto dto) {
        DressCodeRule rule = ruleRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Dress code rule not found with ID: " + id));

        rule.setRuleName(dto.getRuleName());
        rule.setDepartment(dto.getDepartment());
        rule.setRequiredShirtType(dto.getRequiredShirtType());
        rule.setRequiredTrouserType(dto.getRequiredTrouserType());
        rule.setRequiredFootwear(dto.getRequiredFootwear());
        rule.setIdCardMandatory(dto.getIdCardMandatory());
        rule.setUniformColors(dto.getUniformColors());
        rule.setPermittedAccessories(dto.getPermittedAccessories());
        if (dto.getIsActive() != null) {
            rule.setIsActive(dto.getIsActive());
        }

        return mapToDto(ruleRepository.save(rule));
    }

    private DressCodeRuleDto mapToDto(DressCodeRule rule) {
        return DressCodeRuleDto.builder()
                .id(rule.getId())
                .ruleName(rule.getRuleName())
                .department(rule.getDepartment())
                .requiredShirtType(rule.getRequiredShirtType())
                .requiredTrouserType(rule.getRequiredTrouserType())
                .requiredFootwear(rule.getRequiredFootwear())
                .idCardMandatory(rule.getIdCardMandatory())
                .uniformColors(rule.getUniformColors())
                .permittedAccessories(rule.getPermittedAccessories())
                .isActive(rule.getIsActive())
                .build();
    }
}

