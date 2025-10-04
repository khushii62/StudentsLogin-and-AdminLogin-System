package com.thrivesup.studentlogin;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/notice")
public class NoticeServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
        throws ServletException, IOException {
        
        String noticeText = request.getParameter("noticeText");
        String message = "";

        try (Connection con = DBConnection.getConnection()) {
            PreparedStatement ps = con.prepareStatement("INSERT INTO notice (notice) VALUES (?)");
            ps.setString(1, noticeText);
            ps.executeUpdate();

            con.close();
            message = "Notice Posted Successfully!";
        } catch (Exception e) {
            message = "Error: " + e.getMessage();
        }

        request.setAttribute("msg", message);
        request.getRequestDispatcher("adminDashboard.jsp").forward(request, response);
    }
}
