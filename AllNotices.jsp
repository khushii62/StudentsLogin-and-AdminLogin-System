<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.thrivesup.studentlogin.DBConnection" %>

<%
    // Session check (optional)
  //  String username = (String) session.getAttribute("username");
 //   String role = (String) session.getAttribute("role");
 //   if(username == null || !"admin".equals(role)){
        //response.sendRedirect("login.jsp");
 //       return;
   // }
//%>

<!DOCTYPE html>
<html>
<head>
    <title>All Notices</title>
    <link rel="stylesheet" href="css/admin.css">
</head>
<body>
    <div class="container">
        <h2>All Notices</h2>
        <a href="adminDashboard.jsp">Back to Dashboard</a>
        <ul>
        <%
            try (Connection con = DBConnection.getConnection()) {
                Statement st = con.createStatement();
                ResultSet rs = st.executeQuery("SELECT notice, created_at FROM notice ORDER BY created_at DESC");
                while(rs.next()){
        %>
            <li><b><%= rs.getString("created_at") %>:</b> <%= rs.getString("notice") %></li>
        <%
                }
            } catch(Exception e){
                out.println("<li>Error: "+e.getMessage()+"</li>");
            }
        %>
        </ul>
    </div>
</body>
</html>
