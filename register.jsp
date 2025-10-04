<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Student Registration</title>
    <link rel="stylesheet" type="text/css" href="css/Style.css">
</head>
<body>
    <div class="container">
        <h2>Student Registration</h2>

        <% String error = (String)request.getAttribute("errorMessage");
           if(error != null){ %>
            <p style="color:red; font-weight:bold;"><%= error %></p>
        <% } %>

        <form action="register" method="post">
            <input type="text" name="username" placeholder="Full Name" 
                   value="<%= request.getAttribute("username") != null ? request.getAttribute("username") : "" %>" required>

            <input type="email" name="email" placeholder="Email" 
                   value="<%= request.getAttribute("email") != null ? request.getAttribute("email") : "" %>" required>

            <input type="tel" name="contact" minlength="10" maxlength="10" placeholder="Mobile Number" 
                   value="<%= request.getAttribute("contact") != null ? request.getAttribute("contact") : "" %>" required>

            <select id="gender" name="gender" required>
                <option value="" disabled hidden <%= request.getAttribute("gender") == null ? "selected" : "" %>>Gender</option>
                <option value="Male" <%= "Male".equals(request.getAttribute("gender")) ? "selected" : "" %>>Male</option>
                <option value="Female" <%= "Female".equals(request.getAttribute("gender")) ? "selected" : "" %>>Female</option>
            </select>

            <input type="text" name="course" placeholder="Course" 
                   value="<%= request.getAttribute("course") != null ? request.getAttribute("course") : "" %>" required>

            <input type="date" id="dob" name="dob" 
                   value="<%= request.getAttribute("dob") != null ? request.getAttribute("dob") : "" %>" required>

            
        <!--<input type="password" name="password" placeholder="Create Password" required> -->
            <input type="password" name="password" placeholder="Create Password" 
                           required minlength="6" title="Password must be at least 6 characters">
             
            <input type="submit" value="Register">
        </form>
        <a class="login-link" href="login.jsp">Already have an account? Login</a>
    </div>
</body>
</html>
