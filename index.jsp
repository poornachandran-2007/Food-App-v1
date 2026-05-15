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
    <title>FoodApp</title>
    <meta charset="UTF-8">
    <link rel="stylesheet" href="css/style.css">
    <style>
        body {
            /* Beautiful warm sunset gradient for a welcoming food app landing page */
            background: linear-gradient(135deg, #FFE5D9 0%, #FFD6E0 100%) !important;
            background-size: cover;
            background-attachment: fixed;
            display: flex;
            flex-direction: column;
            justify-content: center;
        }
        .welcome-card {
            background: #FFFFFF;
            text-align: center;
            border-top: 6px solid #FF4757;
            padding: 50px 40px;
            border-radius: 24px;
            box-shadow: 0 20px 60px rgba(255, 71, 87, 0.15);
        }
        .welcome-card h2 {
            font-size: 32px;
            color: #FF4757;
            margin-bottom: 30px;
        }
        .welcome-card .btn {
            width: 80%;
            margin-bottom: 12px;
            font-size: 18px;
            padding: 16px;
        }
    </style>
</head>
<body>

<div class="navbar">🍔 FoodApp</div>

<div class="container welcome-card">
    <h2>Welcome to FoodApp</h2>
    <br>
    <a class="btn" href="login.jsp">Login</a>
    <a class="btn" href="register.jsp">Register</a>
</div>

</body>
</html>