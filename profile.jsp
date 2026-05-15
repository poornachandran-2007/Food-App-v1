<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%
    // ── Session Guard ──────────────────────────────────────────
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String profileName  = (String) request.getAttribute("profileName");
    String profileEmail = (String) request.getAttribute("profileEmail");
    String msg          = (String) request.getAttribute("profileMsg");
    String msgType      = (String) request.getAttribute("profileMsgType");

    if (profileEmail == null) profileEmail = (String) session.getAttribute("user");
    if (profileName  == null) profileName  = "";
    if (msg          == null) msg          = request.getParameter("msg");
    if (msgType      == null) msgType       = request.getParameter("type");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Profile — FoodApp</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        body {
            font-family: 'Outfit', sans-serif;
            background: linear-gradient(135deg, #0f0c29 0%, #150e3a 50%, #0f1014 100%);
            min-height: 100vh;
            color: #e8eaf0;
        }

        /* ── Navbar ── */
        .navbar {
            display: flex; align-items: center; justify-content: space-between;
            padding: 15px 30px;
            background: rgba(15, 12, 41, 0.85);
            backdrop-filter: blur(15px);
            border-bottom: 1px solid rgba(255,255,255,0.08);
            font-size: 22px; font-weight: 800;
            position: sticky; top: 0; z-index: 1000;
        }
        .brand { background: linear-gradient(135deg,#FF416C,#FF4B2B); -webkit-background-clip:text; -webkit-text-fill-color:transparent; background-clip:text; }
        .navbar a { color: rgba(255,255,255,0.5); text-decoration: none; font-size: 14px; font-weight: 600; transition: color 0.2s; }
        .navbar a:hover { color: #FF4757; }

        /* ── Page wrapper ── */
        .page-wrap {
            max-width: 760px;
            margin: 40px auto;
            padding: 0 20px 80px;
        }

        /* ── Profile Hero ── */
        .profile-hero {
            text-align: center;
            margin-bottom: 36px;
            animation: slideUp 0.55s ease;
        }
        .avatar-circle {
            width: 90px; height: 90px;
            border-radius: 50%;
            background: linear-gradient(135deg, #FF416C, #FF4B2B);
            display: flex; align-items: center; justify-content: center;
            font-size: 36px; font-weight: 800; color: #fff;
            margin: 0 auto 16px;
            box-shadow: 0 0 0 4px rgba(255,65,108,0.2), 0 8px 30px rgba(255,65,108,0.3);
            animation: pulse 3s infinite;
        }
        @keyframes pulse {
            0%,100% { box-shadow: 0 0 0 4px rgba(255,65,108,0.2), 0 8px 30px rgba(255,65,108,0.3); }
            50%      { box-shadow: 0 0 0 10px rgba(255,65,108,0.1), 0 8px 30px rgba(255,65,108,0.3); }
        }
        .profile-name  { font-size: 26px; font-weight: 800; color: #fff; }
        .profile-email { font-size: 14px; color: rgba(255,255,255,0.45); margin-top: 4px; }

        /* ── Cards ── */
        .card {
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.10);
            border-radius: 22px;
            padding: 28px 30px;
            margin-bottom: 20px;
            animation: slideUp 0.6s ease;
        }
        .card-title {
            font-size: 17px; font-weight: 800; color: #fff;
            margin-bottom: 22px;
            display: flex; align-items: center; gap: 10px;
            padding-bottom: 14px;
            border-bottom: 1px solid rgba(255,255,255,0.08);
        }

        /* ── Form fields ── */
        .field { display: flex; flex-direction: column; gap: 6px; margin-bottom: 16px; }
        .field label { font-size: 12px; font-weight: 700; color: rgba(255,255,255,0.45); text-transform: uppercase; letter-spacing: 0.6px; }
        .field input {
            padding: 13px 16px;
            border-radius: 12px;
            border: 1.5px solid rgba(255,255,255,0.12);
            background: rgba(255,255,255,0.06);
            color: #fff; font-size: 15px; font-family: 'Outfit', sans-serif;
            outline: none; transition: border-color 0.25s, background 0.25s, box-shadow 0.25s;
        }
        .field input::placeholder { color: rgba(255,255,255,0.25); }
        .field input:focus { border-color: #FF4757; background: rgba(255,255,255,0.09); box-shadow: 0 0 0 3px rgba(255,71,87,0.15); }
        .field input:disabled { opacity: 0.5; cursor: not-allowed; }

        /* ── Buttons ── */
        .btn-save {
            padding: 13px 28px;
            background: linear-gradient(135deg, #FF416C, #FF4B2B);
            color: #fff; border: none; border-radius: 12px;
            font-size: 15px; font-weight: 700; font-family: 'Outfit', sans-serif;
            cursor: pointer; transition: opacity 0.2s, transform 0.2s;
            box-shadow: 0 8px 24px rgba(255,65,108,0.3);
        }
        .btn-save:hover { opacity: 0.9; transform: translateY(-2px); }

        /* ── Message banner ── */
        .msg-banner {
            padding: 12px 18px; border-radius: 12px;
            font-size: 14px; font-weight: 600;
            margin-bottom: 20px;
            animation: slideUp 0.4s ease;
        }
        .msg-success { background: rgba(46,213,115,0.12); border: 1px solid rgba(46,213,115,0.28); color: #2ed573; }
        .msg-error   { background: rgba(255,65,108,0.12); border: 1px solid rgba(255,65,108,0.28); color: #FF4757; }

        /* ── Stats row ── */
        .stats-row { display: flex; gap: 16px; margin-bottom: 20px; flex-wrap: wrap; }
        .stat-card {
            flex: 1; min-width: 120px;
            background: rgba(255,255,255,0.04);
            border: 1px solid rgba(255,255,255,0.08);
            border-radius: 16px; padding: 18px;
            text-align: center;
            animation: slideUp 0.5s ease;
        }
        .stat-val   { font-size: 26px; font-weight: 800; color: #FF4757; }
        .stat-label { font-size: 12px; color: rgba(255,255,255,0.4); font-weight: 600; margin-top: 4px; }

        /* ── Quick links ── */
        .quick-links { display: flex; gap: 12px; flex-wrap: wrap; margin-top: 8px; }
        .quick-link {
            flex: 1; min-width: 130px;
            display: flex; align-items: center; gap: 10px;
            padding: 14px 18px;
            background: rgba(255,255,255,0.04);
            border: 1px solid rgba(255,255,255,0.09);
            border-radius: 14px; text-decoration: none;
            color: rgba(255,255,255,0.7); font-weight: 600; font-size: 14px;
            transition: background 0.2s, border-color 0.2s, color 0.2s, transform 0.2s;
        }
        .quick-link:hover { background: rgba(255,71,87,0.1); border-color: #FF4757; color: #fff; transform: translateY(-2px); }
        .quick-link .ql-icon { font-size: 20px; }

        @keyframes slideUp {
            from { opacity: 0; transform: translateY(22px); }
            to   { opacity: 1; transform: translateY(0); }
        }
    </style>
</head>
<body>

<!-- ── Navbar ── -->
<nav class="navbar">
    <span>🍔 <span class="brand">FoodApp</span></span>
    <div style="display:flex; gap:20px; align-items:center;">
        <a href="hotels.jsp">🏠 Home</a>
        <a href="OrderHistoryServlet">📜 My Orders</a>
        <a href="LogoutServlet" style="color: rgba(255,255,255,0.3);">Logout</a>
    </div>
</nav>

<div class="page-wrap">

    <!-- ── Profile Hero ── -->
    <div class="profile-hero">
        <div class="avatar-circle">
            <%= profileName != null && !profileName.isEmpty()
                ? String.valueOf(profileName.charAt(0)).toUpperCase()
                : String.valueOf(profileEmail.charAt(0)).toUpperCase() %>
        </div>
        <div class="profile-name"><%= profileName != null && !profileName.isEmpty() ? profileName : "User" %></div>
        <div class="profile-email"><%= profileEmail %></div>
    </div>

    <!-- ── Message Banner ── -->
    <% if (msg != null && !msg.isEmpty()) { %>
    <div class="msg-banner msg-<%= msgType != null ? msgType : "success" %>">
        <%= "success".equals(msgType) ? "✅ " : "❌ " %><%= msg %>
    </div>
    <% } %>

    <!-- ── Quick Links ── -->
    <div class="quick-links" style="margin-bottom:24px;">
        <a href="OrderHistoryServlet" class="quick-link"><span class="ql-icon">📦</span> My Orders</a>
        <a href="hotels.jsp" class="quick-link"><span class="ql-icon">🍔</span> Browse Menu</a>
        <a href="cart.jsp" class="quick-link"><span class="ql-icon">🛒</span> My Cart</a>
        <a href="LogoutServlet" class="quick-link" style="border-color:rgba(255,65,108,0.2);"><span class="ql-icon">🚪</span> Logout</a>
    </div>

    <!-- ── Update Display Name ── -->
    <div class="card">
        <div class="card-title">👤 Update Display Name</div>
        <form action="ProfileServlet" method="post">
            <input type="hidden" name="action" value="updateName">
            <div class="field">
                <label>Display Name</label>
                <input type="text" name="name" id="newName"
                       value="<%= profileName != null ? profileName : "" %>"
                       placeholder="Enter your display name" required>
            </div>
            <button type="submit" class="btn-save">💾 Save Name</button>
        </form>
    </div>

    <!-- ── Change Password ── -->
    <div class="card">
        <div class="card-title">🔒 Change Password</div>
        <form action="ProfileServlet" method="post" onsubmit="return validatePwd()">
            <input type="hidden" name="action" value="updatePassword">
            <div class="field">
                <label>Current Password</label>
                <input type="password" name="currentPassword" id="curPwd" placeholder="••••••••" required>
            </div>
            <div class="field">
                <label>New Password</label>
                <input type="password" name="newPassword" id="newPwd" placeholder="Min 6 characters" required>
            </div>
            <div class="field">
                <label>Confirm New Password</label>
                <input type="password" name="confirmPassword" id="confPwd" placeholder="Re-enter new password" required>
            </div>
            <button type="submit" class="btn-save">🔑 Change Password</button>
        </form>
    </div>

    <!-- ── Account Info ── -->
    <div class="card">
        <div class="card-title">ℹ️ Account Info</div>
        <div class="field">
            <label>Registered Email</label>
            <input type="email" value="<%= profileEmail %>" disabled>
        </div>
        <div class="field">
            <label>Account Type</label>
            <input type="text" value="<%= "admin@foodapp.com".equals(profileEmail) ? "Administrator" : "Customer" %>" disabled>
        </div>
    </div>

</div>

<script>
function validatePwd() {
    var p1 = document.getElementById('newPwd').value;
    var p2 = document.getElementById('confPwd').value;
    if (p1.length < 6) { alert('New password must be at least 6 characters.'); return false; }
    if (p1 !== p2)      { alert('Passwords do not match!'); return false; }
    return true;
}
</script>

</body>
</html>
