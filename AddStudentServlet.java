package com.thrivesup.studentlogin;

import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import javax.servlet.annotation.WebServlet;

@WebServlet("/addStudent")
public class AddStudentServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String rollNo = request.getParameter("rollno");
        String username = request.getParameter("username");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String course = request.getParameter("course");
        String contact = request.getParameter("contact");
        String dob = request.getParameter("dob");
        String gender = request.getParameter("gender");

        try (Connection con = DBConnection.getConnection()) {

            // ✅ Validations (Utility class se call kar rahe hain)
            String usernameError = ValidationUtils.validateUsername(username);
            String mobileError = ValidationUtils.validateMobile(contact);
            String dobError = ValidationUtils.validateDOB(dob);

            if (usernameError != null || mobileError != null || dobError != null) {
                request.setAttribute("errorMessage",
                        (usernameError != null ? usernameError + " " : "") +
                        (mobileError != null ? mobileError + " " : "") +
                        (dobError != null ? dobError : ""));
                request.getRequestDispatcher("adminDashboard.jsp").forward(request, response);
                return;
            }

            // ✅ Insert query
            PreparedStatement ps = con.prepareStatement(
                    "INSERT INTO studentlogin (rollno, username, email, password, gender, course, contact, dob) VALUES (?,?,?,?,?,?,?,?)");

            ps.setString(1, rollNo);
            ps.setString(2, username);
            ps.setString(3, email);
            ps.setString(4, password);
            ps.setString(5, gender);
            ps.setString(6, course);
            ps.setString(7, contact);
            ps.setString(8, dob);

            int i = ps.executeUpdate();
            if (i > 0) {
                request.setAttribute("successMessage", "✅ Student added successfully!");
            } else {
                request.setAttribute("errorMessage", "❌ Failed to add student!");
            }

            request.getRequestDispatcher("adminDashboard.jsp").forward(request, response);

        } catch (Exception e) {
            request.setAttribute("errorMessage","Email already exist");
            request.getRequestDispatcher("adminDashboard.jsp").forward(request, response);
        }
    }
}
