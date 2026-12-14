package com.example.devops;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;

/** Unit test executed by Maven when the test phase runs. */
class AppTest {
    @Test
    void greetingIncludesName() {
        // Call the method, then compare its actual result with the expected result.
        assertEquals("Hello, Sahil! Maven build is ready.", App.greeting("Sahil"));
    }
}
