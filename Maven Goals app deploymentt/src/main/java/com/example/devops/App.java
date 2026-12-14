package com.example.devops;

/**
 * Small application used for the Maven build exercise.
 * Maven compiles this source into target/classes/com/example/devops/App.class.
 */
public class App {
    public static void main(String[] args) {
        // Call our method and print the returned message.
        System.out.println(greeting("DevOps learner"));
    }

    /**
     * Creates a greeting message.
     * @param name name to include in the message
     * @return greeting text
     */
    public static String greeting(String name) {
        return "Hello, " + name + "! Maven build is ready.";
    }
}
