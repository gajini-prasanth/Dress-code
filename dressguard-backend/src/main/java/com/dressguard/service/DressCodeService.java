package com.dressguard.service;

import com.dressguard.dto.DressCodeRuleDto;

import java.util.List;

public interface DressCodeService {
    List<DressCodeRuleDto> getAllActiveRules();
    DressCodeRuleDto getRuleByDepartment(String department);
    DressCodeRuleDto createRule(DressCodeRuleDto ruleDto);
    DressCodeRuleDto updateRule(Long id, DressCodeRuleDto ruleDto);
}

