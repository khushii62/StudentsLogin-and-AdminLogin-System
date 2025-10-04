<%@ page import="java.sql.*" %>
<%@ page import="com.thrivesup.studentlogin.DBConnection" %>
<%
    String rollNo = request.getParameter("rollNo");
    String username = request.getParameter("username");
    String course = request.getParameter("course");
    String contact = request.getParameter("contact");
    String dob = request.getParameter("dob");

    try (Connection con = DBConnection.getConnection()) {
        PreparedStatement ps = con.prepareStatement(
            "UPDATE studentlogin SET username=?, course=?, contact=?, dob=? WHERE rollNo=?"
        );
        ps.setString(1, username);
        ps.setString(2, course);
        ps.setString(3, contact);
        ps.setString(4, dob);
        ps.setString(5, rollNo);

        int i = ps.executeUpdate();
        if(i > 0) {
            out.println("<script>alert('Details updated successfully!'); window.location='student_dashboard.jsp';</script>");
        } else {
            out.println("<script>alert('Update failed!'); window.location='student_dashboard.jsp';</script>");
        }
    } catch(Exception e) {
        out.println("<script>alert('Error: "+e.getMessage()+"'); window.location='student_dashboard.jsp';</script>");
    }
%>
