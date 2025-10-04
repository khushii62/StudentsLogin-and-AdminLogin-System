<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Login</title>
    <link rel="stylesheet" type="text/css" href="css/Style.css">
    </head>
<body>
    <div class="container">
        <h2>Login</h2>

        <% 
            String error = (String)request.getAttribute("errorMessage");
            if(error != null){ 
        %>
            <p class="error-message"><%= error %></p>
        <% } %>

        <form action="<%=request.getContextPath()%>/login" method="post">
            <input type="email" name="email" placeholder="Email" required>
            <input type="password" name="password" placeholder="Password" required>

            <select name="usertype" required>
                <option value="student">Student</option>
                <option value="admin">Admin</option>
            </select>

            <input type="submit" value="Login">
        </form>

        <a class="register-link" href="register.jsp">Don't have an account? Register</a>
    </div>
</body>
</html>
