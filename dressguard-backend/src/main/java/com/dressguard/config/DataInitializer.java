package com.dressguard.config;

import com.dressguard.entity.Role;
import com.dressguard.entity.User;
import com.dressguard.entity.DressCodeRule;
import com.dressguard.entity.Student;
import com.dressguard.repository.RoleRepository;
import com.dressguard.repository.UserRepository;
import com.dressguard.repository.DressCodeRuleRepository;
import com.dressguard.repository.StudentRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.password.PasswordEncoder;

@Configuration
@RequiredArgsConstructor
@Slf4j
public class DataInitializer {

    private final RoleRepository roleRepository;
    private final UserRepository userRepository;
    private final DressCodeRuleRepository dressCodeRuleRepository;
    private final StudentRepository studentRepository;
    private final PasswordEncoder passwordEncoder;

    @Bean
    public CommandLineRunner initDatabase() {
        return args -> {
            log.info("Checking and initializing default roles and users...");

            // 1. Roles
            Role adminRole = roleRepository.findByName("ROLE_ADMIN").orElseGet(() ->
                    roleRepository.save(Role.builder().name("ROLE_ADMIN").build()));

            Role staffRole = roleRepository.findByName("ROLE_STAFF").orElseGet(() ->
                    roleRepository.save(Role.builder().name("ROLE_STAFF").build()));

            // 2. Users with verified password BCrypt hash
            if (!userRepository.existsByUsername("admin")) {
                userRepository.save(User.builder()
                        .username("admin")
                        .email("admin@dressguard.edu")
                        .password(passwordEncoder.encode("password123"))
                        .fullName("Chief Administrator")
                        .role(adminRole)
                        .department("Administration")
                        .status("ACTIVE")
                        .build());
                log.info("Initialized default admin user: admin / password123");
            } else {
                // Ensure password matches password123
                User admin = userRepository.findByUsername("admin").get();
                admin.setPassword(passwordEncoder.encode("password123"));
                userRepository.save(admin);
            }

            if (!userRepository.existsByUsername("staff_john")) {
                userRepository.save(User.builder()
                        .username("staff_john")
                        .email("john.doe@dressguard.edu")
                        .password(passwordEncoder.encode("password123"))
                        .fullName("Prof. John Doe")
                        .role(staffRole)
                        .department("Computer Science")
                        .status("ACTIVE")
                        .build());
                log.info("Initialized default staff user: staff_john / password123");
            } else {
                User staff = userRepository.findByUsername("staff_john").get();
                staff.setPassword(passwordEncoder.encode("password123"));
                userRepository.save(staff);
            }

            // 3. Dress Code Rules
            if (dressCodeRuleRepository.count() == 0) {
                dressCodeRuleRepository.save(DressCodeRule.builder()
                        .ruleName("Standard Engineering Uniform")
                        .department("Computer Science")
                        .requiredShirtType("Formal Sky Blue Collared Shirt")
                        .requiredTrouserType("Navy Blue Formal Trousers")
                        .requiredFootwear("Formal Black Leather Shoes")
                        .idCardMandatory(true)
                        .uniformColors("Sky Blue, Navy Blue, Black")
                        .permittedAccessories("Analog Watch, Plain Black Belt")
                        .isActive(true)
                        .build());
                log.info("Initialized default dress code rules.");
            }

            // 4. Sample Students
            if (studentRepository.count() == 0) {
                studentRepository.save(Student.builder()
                        .studentId("STU2026001")
                        .registerNumber("910023104001")
                        .fullName("Aarav Sharma")
                        .className("Final Year B.Tech")
                        .department("Computer Science")
                        .section("A")
                        .status("ACTIVE")
                        .build());

                studentRepository.save(Student.builder()
                        .studentId("STU2026002")
                        .registerNumber("910023104002")
                        .fullName("Ananya Patel")
                        .className("Final Year B.Tech")
                        .department("Computer Science")
                        .section("A")
                        .status("ACTIVE")
                        .build());

                studentRepository.save(Student.builder()
                        .studentId("STU2026003")
                        .registerNumber("910023104003")
                        .fullName("Rohan Verma")
                        .className("Third Year B.Tech")
                        .department("Computer Science")
                        .section("B")
                        .status("ACTIVE")
                        .build());

                log.info("Initialized sample students.");
            }
        };
    }
}

