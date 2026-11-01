package com.dressguard.controller;

import com.dressguard.dto.ApiResponse;
import com.dressguard.dto.DressCodeRuleDto;
import com.dressguard.service.DressCodeService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/dress-code/rules")
@RequiredArgsConstructor
public class DressCodeController {

    private final DressCodeService dressCodeService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<DressCodeRuleDto>>> getAllRules() {
        List<DressCodeRuleDto> rules = dressCodeService.getAllActiveRules();
        return ResponseEntity.ok(ApiResponse.ok("Dress code rules retrieved", rules));
    }

    @GetMapping("/department/{dept}")
    public ResponseEntity<ApiResponse<DressCodeRuleDto>> getRuleByDepartment(@PathVariable String dept) {
        DressCodeRuleDto rule = dressCodeService.getRuleByDepartment(dept);
        return ResponseEntity.ok(ApiResponse.ok("Dress code rule retrieved", rule));
    }

    @PostMapping
    public ResponseEntity<ApiResponse<DressCodeRuleDto>> createRule(@Valid @RequestBody DressCodeRuleDto ruleDto) {
        DressCodeRuleDto created = dressCodeService.createRule(ruleDto);
        return ResponseEntity.ok(ApiResponse.ok("Dress code rule created", created));
    }

    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<DressCodeRuleDto>> updateRule(
            @PathVariable Long id,
            @Valid @RequestBody DressCodeRuleDto ruleDto
    ) {
        DressCodeRuleDto updated = dressCodeService.updateRule(id, ruleDto);
        return ResponseEntity.ok(ApiResponse.ok("Dress code rule updated", updated));
    }
}

