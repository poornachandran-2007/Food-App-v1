<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    // --- Persistent Login Check ---
    if (session.getAttribute("user") == null) {
        Cookie[] cookies = request.getCookies();
        if (cookies != null) {
            for (Cookie c : cookies) {
                if ("foodapp_user".equals(c.getName())) {
                    String savedEmail = c.getValue();
                    session.setAttribute("user", savedEmail);
                    if ("admin@foodapp.com".equals(savedEmail)) {
                        response.sendRedirect("admin.jsp");
                    } else {
                        response.sendRedirect("hotels.jsp");
                    }
                    return;
                }
            }
        }
    } else {
        // user already has a session
        String email = (String) session.getAttribute("user");
        if ("admin@foodapp.com".equals(email)) {
            response.sendRedirect("admin.jsp");
        } else {
            response.sendRedirect("hotels.jsp");
        }
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Login</title>
    <link rel="stylesheet" href="css/style.css">
    <style>
        body {
            /* Rich midnight magenta to pitch black for a very immersive login focus */
            background: radial-gradient(circle at center, #260e1d 0%, #0f1014 80%) !important;
        }
        .login-box {
            /* Attractive glassmorphic form to match the premium background */
            background: rgba(255, 255, 255, 0.03) !important;
            backdrop-filter: blur(25px);
            -webkit-backdrop-filter: blur(25px);
            border: 1px solid rgba(255, 255, 255, 0.08) !important;
            box-shadow: 0 20px 50px rgba(0, 0, 0, 0.6), inset 0 0 20px rgba(255, 255, 255, 0.02) !important;
            color: #FFFFFF !important;
        }
        .login-box h2 {
            color: #FFFFFF !important;
            text-shadow: 0 0 15px rgba(255, 71, 87, 0.4);
        }
        .login-box input[type="email"], 
        .login-box input[type="password"] {
            background: rgba(0, 0, 0, 0.2) !important;
            border: 1px solid rgba(255, 255, 255, 0.1) !important;
            color: #FFFFFF !important;
            box-shadow: inset 0 2px 5px rgba(0,0,0,0.3) !important;
        }
        .login-box input[type="email"]:focus, 
        .login-box input[type="password"]:focus {
            border-color: #FF4757 !important;
            background: rgba(255, 71, 87, 0.05) !important;
            box-shadow: 0 0 10px rgba(255, 71, 87, 0.3) !important;
        }
        .navbar {
            background: transparent !important;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1) !important;
            box-shadow: none !important;
            color: #FFFFFF !important;
        }
    </style>
</head>
<body>

<div class="navbar">🍔 FoodApp</div>

<div class="form-box login-box">
    <h2>Login</h2>

    <%
        String loginError = request.getParameter("error");
        if ("invalid".equals(loginError)) { %>
    <div style="background:rgba(255,71,87,0.12); border:1px solid rgba(255,71,87,0.3); color:#FF4757;
                border-radius:10px; padding:10px 14px; font-size:13px; font-weight:600; margin-bottom:14px;">
        ❌ Invalid email or password. Please try again.
    </div>
    <% } else if ("server".equals(loginError)) { %>
    <div style="background:rgba(255,165,2,0.12); border:1px solid rgba(255,165,2,0.3); color:#ffa502;
                border-radius:10px; padding:10px 14px; font-size:13px; font-weight:600; margin-bottom:14px;">
        ⚠️ Server error. Please try again or contact support.
    </div>
    <% } else if ("db".equals(loginError)) { %>
    <div style="background:rgba(255,165,2,0.12); border:1px solid rgba(255,165,2,0.3); color:#ffa502;
                border-radius:10px; padding:10px 14px; font-size:13px; font-weight:600; margin-bottom:14px;">
        🔌 Database connection failed. Please make sure MySQL is running and the database exists.
    </div>
    <% } %>
    <form action="LoginServlet" method="post">
        Email:<br>
        <input type="email" name="email" required><br><br>
        Password:<br>
        <input type="password" name="password" required><br><br>
        
        <div style="margin-bottom: 20px; display: flex; align-items: center; gap: 10px; font-size: 14px; color: rgba(255,255,255,0.7);">
            <input type="checkbox" name="remember" id="remember" style="width: 18px; height: 18px; cursor: pointer; accent-color: #FF4757; border-radius: 4px; border: 1px solid rgba(255,255,255,0.3); background: rgba(0,0,0,0.3);">
            <label for="remember" style="cursor: pointer; user-select: none;">Stay Logged In</label>
        </div>

        <input type="submit" value="Login">
    </form>
    <br>
    <a href="register.jsp">New user? Register</a>
</div>

</body>
</html>