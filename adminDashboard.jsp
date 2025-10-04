<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%@ page import="com.thrivesup.studentlogin.DBConnection" %>

<%!
    String generateRollNo() {
        String prefix = "22ENG3CAI10";
        int nextId = 1;
        try (Connection conn = DBConnection.getConnection()) {
            Statement stmt = conn.createStatement();
            ResultSet rs = stmt.executeQuery("SELECT MAX(rollno) FROM studentlogin");
            if(rs.next() && rs.getString(1) != null){
                String lastRoll = rs.getString(1);
                String lastNum = lastRoll.substring(prefix.length());
                nextId = Integer.parseInt(lastNum) + 1;
            }
        } catch(Exception e){
            e.printStackTrace();
        }
        return prefix + String.format("%02d", nextId);
    }
%>

<%
    // Session check
    String username = (String) session.getAttribute("username");
    String role = (String) session.getAttribute("role");
    if(username == null || !"admin".equals(role)){
        response.sendRedirect("login.jsp");
        return;
    }
    String action = request.getParameter("action");

    try (Connection con = DBConnection.getConnection()) {
        if("add".equals(action)){
            String newRollNo = generateRollNo();
            PreparedStatement ps = con.prepareStatement(
                "INSERT INTO studentlogin(rollno, username, email, password, gender, course, contact, dob) VALUES (?,?,?,?,?,?,?,?)"
            );
            ps.setString(1, newRollNo);
            ps.setString(2, request.getParameter("username"));
            ps.setString(3, request.getParameter("email"));
            ps.setString(4, request.getParameter("password"));
            ps.setString(5, request.getParameter("gender"));
            ps.setString(6, request.getParameter("course"));
            ps.setString(7, request.getParameter("contact"));
            ps.setString(8, request.getParameter("dob"));
            ps.executeUpdate();

        } else if("delete".equals(action)){
            PreparedStatement ps = con.prepareStatement("DELETE FROM studentlogin WHERE email=?");
            ps.setString(1, request.getParameter("email"));
            ps.executeUpdate();

        } else if("uploadResult".equals(action)){
            String rollNo = request.getParameter("rollNo");
            int phy = Integer.parseInt(request.getParameter("phy"));
            int chem = Integer.parseInt(request.getParameter("chem"));
            int math = Integer.parseInt(request.getParameter("math"));
            PreparedStatement ps = con.prepareStatement(
                "INSERT INTO results(rollNo, phy, chem, math) VALUES(?,?,?,?) " +
                "ON DUPLICATE KEY UPDATE phy=?, chem=?, math=?"
            );
            ps.setString(1, rollNo);
            ps.setInt(2, phy);
            ps.setInt(3, chem);
            ps.setInt(4, math);
            ps.setInt(5, phy);
            ps.setInt(6, chem);
            ps.setInt(7, math);
            ps.executeUpdate();
        }
    } catch(Exception e){
        if(e.getMessage().contains("Duplicate entry") && e.getMessage().contains("studentlogin.email")){
            out.println("<p style='color:red; font-weight:bold;'>Email already exists</p>");
        }
    }

    // Generate roll no for Add Form
    String newRollNo = generateRollNo();
%>

<!DOCTYPE html>
<html>
<head>
    <title>Admin Dashboard</title>
    <link rel="stylesheet" href="css/admin.css">
    <script src="js/admin.js"></script>  
</head>
<body>
<div class="container">
    <div class="card" style="display:flex; justify-content:space-between; align-items:center;">
        <h2 style="margin:0 auto;">Welcome: <%= username %></h2>
        <div style="display:flex; gap:5px;">
            <button class="btn btn-success" onclick="toggleAddForm()">Add Student</button>
            <button class="btn btn-primary" onclick="toggleResultForm()">Upload Result</button>
            <form id="logoutForm" action="login.jsp" method="post"></form>
            <button class="btn btn-danger" onclick="confirmLogout()">Logout</button>
        </div>
    </div>

<!-- Upload Result Form -->
<div class="card" id="resultForm" style="display:none;">
    <form action="adminDashboard.jsp" method="post">
        <input type="hidden" name="action" value="uploadResult">
        <p>Roll No: <input type="text" name="rollNo" required></p>
        <p>Physics: <input type="number" name="phy" required></p>
        <p>Chemistry: <input type="number" name="chem" required></p>
        <p>Math: <input type="number" name="math" required></p>
        <input type="submit" class="btn btn-success" value="Upload Result">
    </form>
</div>

<!-- Add Student Form -->
<div class="card" id="addForm" style="display:none;">
    <form method="post" action="addStudent">
        <p>Roll No: <input type="text" name="rollno" value="<%= newRollNo %>" readonly></p>
        <p>Username: <input type="text" name="username" value="" required></p>
        <p>Email: <input type="email" name="email" value="" required></p>
        <p>Password: <input type="password" name="password" value="" required></p>
        <p>Course: <input type="text" name="course" value="" required></p>
        <p>Gender:
            <input type="radio" name="gender" value="Male" required> Male
            <input type="radio" name="gender" value="Female" required> Female
        </p>
        <p>Contact: <input type="text" name="contact" value="" required></p>
        <p>DOB: <input type="date" name="dob" value="" required></p>
        <input type="submit" class="btn btn-success" value="Save Student">
    </form>
</div>
<% String error = (String) request.getAttribute("errorMessage");
   String success = (String) request.getAttribute("successMessage");
   if(error != null){ %>
       <p style="color:red; font-weight:bold;"><%= error %></p>
<% } else if(success != null){ %>
       <p style="color:green; font-weight:bold;"><%= success %></p>
<% } %>

<!-- Student List -->
<div class="card">
    <h3>Registered Students</h3>
    <table>
        <tr>
            <th>Roll No</th><th>Username</th><th>Email</th><th>Password</th>
            <th>Gender</th><th>Course</th><th>Contact</th><th>DOB</th><th>Actions</th>
        </tr>
        <%
            try (Connection con = DBConnection.getConnection()) {
                Statement st = con.createStatement();
                ResultSet rs = st.executeQuery("SELECT * FROM studentlogin");
                while(rs.next()){
                    String semail = rs.getString("email");
                    String sroll = rs.getString("rollno");
        %>
        <tr>
            <td><%= sroll %></td>
            <td><%= rs.getString("username") %></td>
            <td><%= semail %></td>
            <td><%= rs.getString("password") %></td>
            <td><%= rs.getString("gender") %></td>
            <td><%= rs.getString("course") %></td>
            <td><%= rs.getString("contact") %></td>
            <td><%= rs.getString("dob") %></td>
            <td>
                <button class="btn btn-primary" onclick="toggleEditForm('editForm-<%=sroll%>')">Edit</button>
                <button class="btn btn-danger" onclick="confirmDelete('<%=semail%>')">Delete</button>
            </td>
        </tr>
       <tr id="editForm-<%=sroll%>" style="display:none; background:#f9f9f9;">
                <td colspan="9">
<form method="post" action="updateStudent">
    <input type="hidden" name="rollNo" value="<%= sroll %>">
    <input type="hidden" name="originPage" value="adminDashboard.jsp"> <!-- NEW -->

    <!-- form fields -->
    <p>Username: <input type="text" name="username" value="<%= rs.getString("username") %>" required></p>
    <p>Password: <input type="password" value="<%= rs.getString("password") %>" readonly></p>
    <p>Course: <input type="text" name="course" value="<%= rs.getString("course") %>" required></p>
    <p>Gender:
        <select name="gender" required>
            <option value="Male" <%= "Male".equals(rs.getString("gender"))?"selected":"" %>>Male</option>
            <option value="Female" <%= "Female".equals(rs.getString("gender"))?"selected":"" %>>Female</option>
        </select>
    </p>
    <p>Contact: <input type="text" name="contact" value="<%= rs.getString("contact") %>" required></p>
    <p>DOB: <input type="date" name="dob" value="<%= rs.getString("dob") %>" required></p>

    <input type="submit" class="btn btn-success" value="Save Changes">
</form>
                </td>
            </tr>
        <%
                }
            } catch(Exception e){
                out.println("<tr><td colspan='9'>Error: "+e.getMessage()+"</td></tr>");
            }
        %>
    </table>
</div>

<!-- Notice Section -->
<div class="card">
    <h3>Post a Notice</h3>
    <form action="notice" method="post">
        <textarea name="noticeText" rows="3" cols="60" placeholder="Enter notice..." required></textarea><br>
        <input type="submit" class="btn btn-success" value="Post Notice">
    </form>

    <h3>Latest Notices</h3>
    <ul>
        <%
            try (Connection con = DBConnection.getConnection()) {
                Statement st = con.createStatement();
                // Only fetch latest 3 notices
                ResultSet rs = st.executeQuery("SELECT notice, created_at FROM notice ORDER BY created_at DESC LIMIT 3");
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
      <a href="AllNotices.jsp" class="btn btn-primary">See All Notices</a>  
</div>

</div>

<script>
function toggleAddForm() { 
    let f = document.getElementById("addForm");
    f.style.display = (f.style.display === "none" || f.style.display === "") ? "block" : "none"; 
}
function toggleResultForm() { 
    let r = document.getElementById("resultForm");
    r.style.display = (r.style.display === "none" || r.style.display === "") ? "block" : "none"; 
}
function confirmDelete(email) { 
    if(confirm("Are you sure you want to delete this student?")) 
        window.location.href = "adminDashboard.jsp?action=delete&email=" + email; 
}
function confirmLogout() { 
    if(confirm("Are you sure you want to logout?")) 
        document.getElementById("logoutForm").submit(); 
}
function toggleEditForm(id) { 
    document.getElementById(id).style.display = "block"; 
}
</script>
</body>
</html>
