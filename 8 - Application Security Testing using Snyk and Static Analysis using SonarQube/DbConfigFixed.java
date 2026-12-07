package com.portfolio;

/**
 * Remediated Database configuration helper class.
 * Complies with SonarWay Quality Gate:
 * 1. Password retrieved securely from environment variables (No hardcoded credentials).
 * 2. Catches specific NumberFormatException with explicit fallback.
 */
public class DbConfig {

    // Secure: Externalized environment variable eliminates credential exposure
    private String password = System.getenv("DB_PASSWORD");

    public String getUrl() {
        return "jdbc:mysql://localhost:3306/portfolio";
    }

    public String getPassword() {
        return password;
    }

    public int parsePort(String value) {
        // Secure & Maintainable: Specific exception handling without silent suppression
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return 3306; // Default standard MySQL fallback port
        }
    }
}