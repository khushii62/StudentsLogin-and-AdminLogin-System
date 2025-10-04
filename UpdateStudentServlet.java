package com.thrivesup.studentlogin;

import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import javax.servlet.annotation.WebServlet;

@WebServlet("/updateStudent")
public class UpdateStudentServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String rollNo = request.getParameter("rollNo");   // hidden
        String username = request.getParameter("username");
        String course = request.getParameter("course");
        String contact = request.getParameter("contact");
        String dob = request.getParameter("dob");
        String gender = request.getParameter("gender"); 
        String originPage = request.getParameter("originPage"); // NEW

        if(originPage == null || originPage.isEmpty()){
            originPage = "dashboard.jsp"; // fallback default
        }

        try (Connection con = DBConnection.getConnection()) {

            // Username validation
            String usernameError = ValidationUtils.validateUsername(username);
            if (usernameError != null) {
                request.setAttribute("errorMessage", usernameError);
                request.getRequestDispatcher(originPage).forward(request, response);
                return;
            }      

            // Mobile validation
            String mobileError = ValidationUtils.validateMobile(contact);
            if (mobileError != null) {
                request.setAttribute("errorMessage", mobileError);
                request.getRequestDispatcher(originPage).forward(request, response);
                return;
            }

            // DOB validation
            String dobError = ValidationUtils.validateDOB(dob);
            if (dobError != null) {
                request.setAttribute("errorMessage", dobError);
                request.getRequestDispatcher(originPage).forward(request, response);
                return;
            }

            // Update query
            PreparedStatement ps = con.prepareStatement(
                "UPDATE studentlogin SET username=?, course=?, contact=?, dob=?, gender=? WHERE rollNo=?"
            );
            ps.setString(1, username.trim());
            ps.setString(2, course.trim());
            ps.setString(3, contact.trim());
            ps.setString(4, dob);
            ps.setString(5, gender);
            ps.setString(6, rollNo);

            int i = ps.executeUpdate();
            if (i > 0) {
                request.setAttribute("successMessage", "Details updated successfully!");
            } else {
                request.setAttribute("errorMessage", "Update failed!");
            }

            // Forward back to the page user came from
            request.getRequestDispatcher(originPage).forward(request, response);

        } catch (Exception e) {
            request.setAttribute("errorMessage", "Error: " + e.getMessage());
            request.getRequestDispatcher(originPage).forward(request, response);
        }
    }
}
