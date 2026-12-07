package com.portfolio;

/**
 * Database configuration helper class.
 * Demonstrates static security flaws caught by SonarQube SAST:
 * 1. Vulnerability / Security Hotspot: Hardcoded credential string.
 * 2. Code Smell: Empty generic exception catch block swallowing errors.
 */
public class DbConfig {

    // SonarQube Vulnerability: Credentials should not be hard-coded (Rule: java:S2068)
    private String password = "admin123";

    public String getUrl() {
        return "jdbc:mysql://localhost:3306/portfolio";
    }

    public String getPassword() {
        return password;
    }

    public int parsePort(String value) {
        // SonarQube Code Smell: Empty catch block ignores caught exception (Rule: java:S1166)
        try {
            return Integer.parseInt(value);
        } catch (Exception e) {
            // Empty catch block
        }
        return 0;
    }
}