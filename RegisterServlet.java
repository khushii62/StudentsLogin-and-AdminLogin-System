package com.thrivesup.studentlogin;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    // Roll number auto-generate
    private static String generateRollNo() {
        String prefix = "22ENG3CAI10";
        int nextId = 1;

        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery("SELECT MAX(rollno) FROM studentlogin")) {

            if (rs.next() && rs.getString(1) != null) {
                String lastRoll = rs.getString(1);
                String lastNum = lastRoll.substring(prefix.length());
                nextId = Integer.parseInt(lastNum) + 1;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        return prefix + String.format("%02d", nextId);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String gender = request.getParameter("gender");
        String course = request.getParameter("course");
        String email = request.getParameter("email");
        String contact = request.getParameter("contact");
        String dob = request.getParameter("dob");
        String password = request.getParameter("password");

        response.setContentType("text/html");

        try (Connection con = DBConnection.getConnection()) {

            // Username validation
            String usernameError = ValidationUtils.validateUsername(username);
            if (usernameError != null) {
                setAttributesBack(request, username, gender, course, email, contact, dob);
                request.setAttribute("errorMessage", usernameError);
                request.getRequestDispatcher("register.jsp").forward(request, response);
                return;
            }

            // Email validation
            String emailError = ValidationUtils.validateEmail(email, con);
            if (emailError != null) {
                setAttributesBack(request, username, gender, course, email, contact, dob);
                request.setAttribute("errorMessage", emailError);
                request.getRequestDispatcher("register.jsp").forward(request, response);
                return;
            }

            // Mobile validation
            String mobileError = ValidationUtils.validateMobile(contact);
            if (mobileError != null) {
                setAttributesBack(request, username, gender, course, email, contact, dob);
                request.setAttribute("errorMessage", mobileError);
                request.getRequestDispatcher("register.jsp").forward(request, response);
                return;
            }

            // DOB validation
            String dobError = ValidationUtils.validateDOB(dob);
            if (dobError != null) {
                setAttributesBack(request, username, gender, course, email, contact, dob);
                request.setAttribute("errorMessage", dobError);
                request.getRequestDispatcher("register.jsp").forward(request, response);
                return;
            }

            // Auto-generate roll number
            String rollno = generateRollNo();

            // Insert into DB
            PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO studentlogin(username, rollno, gender, course, email, contact, dob, password) VALUES(?,?,?,?,?,?,?,?)");
            ps.setString(1, username.trim());
            ps.setString(2, rollno);
            ps.setString(3, gender);
            ps.setString(4, course.trim());
            ps.setString(5, email.trim());
            ps.setString(6, contact.trim());
            ps.setString(7, dob);
            ps.setString(8, password.trim());

            int i = ps.executeUpdate();

            if (i > 0) {
                HttpSession session = request.getSession();
                session.setAttribute("username", username.trim());
                session.setAttribute("rollno", rollno);
                session.setAttribute("gender", gender);
                session.setAttribute("course", course.trim());
                session.setAttribute("email", email.trim());
                session.setAttribute("contact", contact.trim());
                session.setAttribute("dob", dob);

                response.sendRedirect("dashboard.jsp");
            } else {
                setAttributesBack(request, username, gender, course, email, contact, dob);
                request.setAttribute("errorMessage", "Registration failed! Try again.");
                request.getRequestDispatcher("register.jsp").forward(request, response);
            }

        } catch (Exception e) {
            setAttributesBack(request, username, gender, course, email, contact, dob);
            request.setAttribute("errorMessage", "Error: " + e.getMessage());
            request.getRequestDispatcher("register.jsp").forward(request, response);
        }
    }

    private void setAttributesBack(HttpServletRequest request, String username, String gender,
                                   String course, String email, String contact, String dob) {
        request.setAttribute("username", username);
        request.setAttribute("gender", gender);
        request.setAttribute("course", course);
        request.setAttribute("email", email);
        request.setAttribute("contact", contact);
        request.setAttribute("dob", dob);
    }
}
