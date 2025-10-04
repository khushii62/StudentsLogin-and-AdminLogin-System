package com.thrivesup.studentlogin;

import java.sql.*;
import java.time.LocalDate;
import java.time.Period;
import java.util.regex.Pattern;

public class ValidationUtils {

    // Username validation
    public static String validateUsername(String username) {
        username = username.trim().replaceAll("\\s+", " ");
        if (username.length() < 2 || username.length() > 20)
            return "Invalid Name! Name must be 2–30 characters long.";
        if (!username.matches("^[A-Za-z ]+$"))
            return "Invalid Name! Name must contain only alphabets.";
        return null;
    }

    // Email validation
    public static String validateEmail(String email, Connection con) throws SQLException {
        email = email.trim();
        if (!Pattern.matches(
                "^[A-Za-z0-9._%+-]+@(gmail\\.com|yahoo\\.com|outlook\\.com|hotmail\\.com|rediffmail\\.com)$",
                email)) {
            return "Invalid Email format. Only Gmail, Yahoo, Outlook, Hotmail, Rediffmail allowed.";
        }

        try (PreparedStatement ps = con.prepareStatement(
                "SELECT COUNT(*) FROM studentlogin WHERE email=?")) {
            ps.setString(1, email);
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                if (rs.getInt(1) > 0)
                    return "Email already exists! Try another.";
            }
        }
        return null;
    }

    // Mobile validation
    public static String validateMobile(String mobile) {
        if (!mobile.matches("^[6-9]\\d{9}$")) {
            return "Invalid Mobile Number! Must be 10 digits starting with 6-9.";
        }
        return null;
    }

    // DOB validation
    public static String validateDOB(String dobStr) {
        try {
            LocalDate dob = LocalDate.parse(dobStr);
            LocalDate today = LocalDate.now();

            if (dob.isAfter(today)) {
                return "DOB cannot be in the future.";
            }

            int age = Period.between(dob, today).getYears();
            if (age < 14) {
                return "Minimum age must be 14 years.";
            } else if (age > 80) {
                return "Maximum age must be 80 years.";
            }
        } catch (Exception e) {
            return "Invalid DOB format! Use yyyy-mm-dd.";
        }
        return null;
    }
}
