package com.devops.practice;

import org.junit.Test;
import static org.junit.Assert.assertTrue;

public class HealthCheckTest {
    @Test
    public void applicationNameShouldBePresent() {
        String applicationName = "Day 78-79 CI/CD is working!";
        assertTrue(applicationName.contains("CI/CD"));
    }
}
