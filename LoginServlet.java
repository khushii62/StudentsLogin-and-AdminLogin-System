package com.thrivesup.studentlogin;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email").trim();
        String password = request.getParameter("password").trim();
        String userType = request.getParameter("usertype").trim();

        try (Connection con = DBConnection.getConnection()) {

            if ("admin".equals(userType)) {
                // ===== Admin Login =====
                PreparedStatement ps = con.prepareStatement(
                        "SELECT * FROM adminlogin WHERE email=? AND password=?");
                ps.setString(1, email);
                ps.setString(2, password);
                ResultSet rs = ps.executeQuery();

                if (rs.next()) {
                    HttpSession session = request.getSession();
                    session.setAttribute("role", "admin");
                    session.setAttribute("username", rs.getString("username"));

                    response.sendRedirect(request.getContextPath() + "/adminDashboard.jsp");
                } else {
                    request.setAttribute("errorMessage", "Invalid Admin Email or Password!");
                    request.getRequestDispatcher("login.jsp").forward(request, response);
                }

            } else {
                // ===== Student Login =====
                PreparedStatement ps = con.prepareStatement(
                        "SELECT * FROM studentlogin WHERE email=?");
                ps.setString(1, email);
                ResultSet rs = ps.executeQuery();

                HttpSession session = request.getSession();

                if (rs.next()) {
                    String dbPassword = rs.getString("password");

                    if (dbPassword == null || !dbPassword.equals(password)) {
                        request.setAttribute("errorMessage", "Invalid Student Email or Password!");
                        request.getRequestDispatcher("login.jsp").forward(request, response);
                        return;
                    }

                    // ✅ set all details in session
                    session.setAttribute("role", "student");
                    session.setAttribute("rollno", rs.getString("rollno"));
                    session.setAttribute("username", rs.getString("username"));
                    session.setAttribute("email", rs.getString("email"));
                    session.setAttribute("course", rs.getString("course"));
                    session.setAttribute("contact", rs.getString("contact"));
                    session.setAttribute("dob", rs.getString("dob"));

                    response.sendRedirect(request.getContextPath() + "/dashboard.jsp");

                } else {
                    // Student email not found
                    request.setAttribute("errorMessage", "Invalid Student Email or Password!");
                    request.getRequestDispatcher("login.jsp").forward(request, response);
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "Error: " + e.getMessage());
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }
}
