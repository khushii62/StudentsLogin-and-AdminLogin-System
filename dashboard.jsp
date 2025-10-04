<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.thrivesup.studentlogin.DBConnection" %>
<%
    String username = (String) session.getAttribute("username");
    String email = (String) session.getAttribute("email");
    if(username == null || email == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Student Dashboard</title>   
    <link rel="stylesheet" href="css/Student.css">
    <script src="js/Student.js"></script>  
</head>

<body>
<div class="container">
<h2 style="display: flex; justify-content: space-between; align-items: center;">
    Welcome, <%= username %>
    <span>
        <button class="btn btn-success" onclick="enableEdit()">Edit Details</button>
        <form id="logoutForm" action="login.jsp" method="post" style="display:inline;">
            <button type="button" class="btn btn-logout" onclick="confirmLogout()">Logout</button>
        </form>
    </span>
</h2>  

<%
   String error = (String) session.getAttribute("errorMessage");
   String success = (String) session.getAttribute("successMessage");
   if(error != null){ %>
       <p style="color:red; font-weight:bold;"><%= error %></p>
<% session.removeAttribute("errorMessage"); } 
   else if(success != null){ %>
       <p style="color:green; font-weight:bold;"><%= success %></p>
<% session.removeAttribute("successMessage"); } %>

<!-- Student Details -->
<div class="section">
    <h3>Your Details</h3>
    <%
        String rollNo="", uname="", uemail="", course="", contact="", dob="", gender="";
        try (Connection con = DBConnection.getConnection()) {
            PreparedStatement ps = con.prepareStatement(
                "SELECT rollNo, username, email, course, contact, dob, gender FROM studentlogin WHERE email=?"
            );
            ps.setString(1, email);
            ResultSet rs = ps.executeQuery();
            if(rs.next()) {
                rollNo = rs.getString("rollNo");
                uname = rs.getString("username");
                uemail = rs.getString("email");
                course = rs.getString("course");
                contact = rs.getString("contact");
                dob = rs.getString("dob");
                gender = rs.getString("gender");
            }
        } catch(Exception e) {
            out.println("<p>Error: "+e.getMessage()+"</p>");
        }
    %>

    <!-- Display Details -->
    <table id="detailsTable">
        <tr><th>Roll No</th><td><%= rollNo %></td></tr>
        <tr><th>Name</th><td><%= uname %></td></tr>
        <tr><th>Email</th><td><%= uemail %></td></tr>
        <tr><th>Course</th><td><%= course %></td></tr>
        <tr><th>Contact</th><td><%= contact %></td></tr>
        <tr><th>DOB</th><td><%= dob %></td></tr>
        <tr><th>Gender</th><td><%= gender %></td></tr>             
    </table> 
              
    <!-- Edit Form -->
    <form id="editForm" method="post" action="<%=request.getContextPath()%>/updateStudent" style="display:none;">
        <input type="hidden" name="rollNo" value="<%= rollNo %>">

        <label>Name:</label><br>
        <input type="text" name="username" value="<%= uname %>" required><br><br>

        <label>Course:</label><br>
        <input type="text" name="course" value="<%= course %>" required><br><br>

        <label>Contact:</label><br>
        <input type="text" name="contact" value="<%= contact %>" required><br><br>

        <label>DOB:</label><br>
        <input type="date" name="dob" value="<%= dob %>" required><br><br>

        <p>Gender: 
            <input type="radio" name="gender" value="Male" <%= "Male".equals(gender) ? "checked" : "" %>> Male
            <input type="radio" name="gender" value="Female" <%= "Female".equals(gender) ? "checked" : "" %>> Female
        </p>

        <button type="submit" class="btn btn-success">Update</button>
    </form>
</div>

<!-- Notices Section -->
<div class="section">
<h3>📢 Latest Notices</h3>
<ul>
    <%
        try (Connection con = DBConnection.getConnection()) {
            Statement st = con.createStatement();
            ResultSet rs = st.executeQuery("SELECT notice, created_at FROM notice ORDER BY created_at DESC LIMIT 3");
            boolean hasNotice = false;
            while(rs.next()) {
                hasNotice = true;
    %>
                <li><b><%= rs.getString("created_at") %>:</b> <%= rs.getString("notice") %></li>
    <%
            }
            if(!hasNotice) {
                out.println("<li>No notices available</li>");
            }
        } catch(Exception e) {
            out.println("<li>Error: "+e.getMessage()+"</li>");
        }
    %>
</ul>
<a href="AllNotices.jsp" 
   style="background-color:#007bff; color:white; padding:8px 16px; 
          border:none; border-radius:5px; text-decoration:none; 
          font-weight:bold; display:inline-block; margin-top:10px;">
   See All Notices
</a>
</div>

<!-- Result Section -->
<h3>Your Result</h3>
<%
try (Connection con = DBConnection.getConnection()) {
    PreparedStatement ps = con.prepareStatement("SELECT phy, chem, math FROM results WHERE rollNo=?");
    ps.setString(1, rollNo);
    ResultSet rs = ps.executeQuery();
    if(rs.next()){
%>
    <table>
        <tr><th>Subject</th><th>Marks</th></tr>
        <tr><td>Physics</td><td><%= rs.getInt("phy") %></td></tr>
        <tr><td>Chemistry</td><td><%= rs.getInt("chem") %></td></tr>
        <tr><td>Math</td><td><%= rs.getInt("math") %></td></tr>
    </table>
<%
    } else {
        out.println("<p>Result not uploaded yet.</p>");
    }
} catch(Exception e){
    out.println("<p>Error: "+e.getMessage()+"</p>");
}
%>

<script>
function confirmLogout() {
    if (confirm("Are you sure you want to logout?")) {
        document.getElementById("logoutForm").submit();  
    }
}
function enableEdit() {
    document.getElementById("editForm").style.display = "block";
    document.getElementById("detailsTable").style.display = "none";
}
</script>
</div>
</body>
</html>
