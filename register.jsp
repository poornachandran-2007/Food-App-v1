<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    String regError = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>FoodApp — Create Account</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        body {
            font-family: 'Outfit', sans-serif;
            min-height: 100vh;
            background: radial-gradient(ellipse at top left, #1a0a2e 0%, #0f1014 60%) fixed;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
        }

        /* ── Navbar ── */
        .navbar {
            position: fixed;
            top: 0; left: 0; right: 0;
            background: transparent;
            border-bottom: 1px solid rgba(255,255,255,0.08);
            padding: 14px 32px;
            font-size: 22px;
            font-weight: 800;
            color: #fff;
            display: flex;
            align-items: center;
            gap: 10px;
            z-index: 100;
            backdrop-filter: blur(10px);
        }
        .navbar span { color: #FF4757; }
        .navbar a {
            margin-left: auto;
            color: rgba(255,255,255,0.6);
            font-size: 14px;
            font-weight: 500;
            text-decoration: none;
            transition: color 0.2s;
        }
        .navbar a:hover { color: #FF4757; }

        /* ── Card ── */
        .register-card {
            background: rgba(255,255,255,0.04);
            backdrop-filter: blur(24px);
            -webkit-backdrop-filter: blur(24px);
            border: 1px solid rgba(255,255,255,0.1);
            border-radius: 24px;
            padding: 44px 40px;
            width: 420px;
            box-shadow: 0 24px 64px rgba(0,0,0,0.6), inset 0 0 20px rgba(255,255,255,0.02);
            animation: slideUp 0.55s cubic-bezier(0.25,0.8,0.25,1);
        }

        @keyframes slideUp {
            from { opacity: 0; transform: translateY(28px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        /* ── Header ── */
        .card-header { text-align: center; margin-bottom: 32px; }
        .card-icon {
            width: 58px; height: 58px;
            background: linear-gradient(135deg, #FF416C, #FF4B2B);
            border-radius: 16px;
            display: inline-flex; align-items: center; justify-content: center;
            font-size: 26px;
            margin-bottom: 16px;
            box-shadow: 0 8px 24px rgba(255,65,108,0.35);
        }
        .card-header h2 {
            color: #fff;
            font-size: 26px;
            font-weight: 800;
            margin-bottom: 6px;
            text-shadow: 0 0 20px rgba(255,71,87,0.3);
        }
        .card-header p { color: rgba(255,255,255,0.45); font-size: 14px; }

        /* ── Error Banner ── */
        .error-banner {
            background: rgba(255,65,108,0.12);
            border: 1px solid rgba(255,65,108,0.35);
            border-radius: 10px;
            padding: 12px 16px;
            color: #ff6b87;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 20px;
            text-align: center;
            display: flex; align-items: center; justify-content: center; gap: 8px;
        }

        /* ── Form Fields ── */
        .field { margin-bottom: 18px; }
        .field label {
            display: block;
            color: rgba(255,255,255,0.6);
            font-size: 12px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.8px;
            margin-bottom: 8px;
        }
        .field-wrap {
            position: relative;
        }
        .field-icon {
            position: absolute;
            left: 14px;
            top: 50%;
            transform: translateY(-50%);
            font-size: 16px;
            pointer-events: none;
        }
        .field input {
            width: 100%;
            padding: 14px 14px 14px 42px;
            background: rgba(0,0,0,0.25);
            border: 1px solid rgba(255,255,255,0.1);
            border-radius: 12px;
            color: #fff;
            font-size: 15px;
            font-family: 'Outfit', sans-serif;
            outline: none;
            transition: all 0.25s;
        }
        .field input::placeholder { color: rgba(255,255,255,0.28); }
        .field input:focus {
            border-color: #FF4757;
            background: rgba(255,71,87,0.06);
            box-shadow: 0 0 0 3px rgba(255,71,87,0.18);
        }
        .field input.valid   { border-color: #2ed573; }
        .field input.invalid { border-color: #ff4757; }

        /* Password toggle */
        .toggle-pw {
            position: absolute;
            right: 14px;
            top: 50%;
            transform: translateY(-50%);
            cursor: pointer;
            font-size: 16px;
            color: rgba(255,255,255,0.35);
            user-select: none;
            transition: color 0.2s;
        }
        .toggle-pw:hover { color: rgba(255,255,255,0.7); }

        /* ── Password Strength ── */
        .strength-bar {
            display: flex; gap: 5px;
            margin-top: 8px;
        }
        .strength-seg {
            flex: 1; height: 4px;
            border-radius: 4px;
            background: rgba(255,255,255,0.1);
            transition: background 0.3s;
        }
        .strength-label {
            font-size: 11px;
            color: rgba(255,255,255,0.4);
            margin-top: 5px;
            text-align: right;
            transition: color 0.3s;
        }

        /* ── Match hint ── */
        .match-hint {
            font-size: 12px;
            margin-top: 6px;
            min-height: 16px;
            transition: color 0.2s;
        }
        .match-hint.ok    { color: #2ed573; }
        .match-hint.fail  { color: #ff4757; }

        /* ── Submit ── */
        .btn-register {
            width: 100%;
            padding: 15px;
            background: linear-gradient(135deg, #FF416C, #FF4B2B);
            color: #fff;
            border: none;
            border-radius: 14px;
            font-size: 16px;
            font-weight: 800;
            font-family: 'Outfit', sans-serif;
            cursor: pointer;
            letter-spacing: 0.5px;
            box-shadow: 0 8px 28px rgba(255,65,108,0.35);
            transition: all 0.3s cubic-bezier(0.25,0.8,0.25,1);
            margin-top: 8px;
        }
        .btn-register:hover {
            transform: translateY(-3px);
            box-shadow: 0 12px 36px rgba(255,65,108,0.45);
        }
        .btn-register:active { transform: translateY(0); }

        /* ── Footer Link ── */
        .footer-link {
            text-align: center;
            margin-top: 22px;
            font-size: 14px;
            color: rgba(255,255,255,0.4);
        }
        .footer-link a {
            color: #FF4757;
            font-weight: 700;
            text-decoration: none;
        }
        .footer-link a:hover { text-decoration: underline; }

        /* ── Divider ── */
        .divider {
            display: flex; align-items: center; gap: 12px;
            margin: 8px 0 20px;
        }
        .divider hr { flex: 1; border: none; border-top: 1px solid rgba(255,255,255,0.1); }
        .divider span { font-size: 12px; color: rgba(255,255,255,0.3); }
    </style>
</head>
<body>

<!-- Navbar -->
<nav class="navbar">
    <span>🍔</span> FoodApp
    <a href="login.jsp">← Back to Login</a>
</nav>

<!-- Register Card -->
<div class="register-card">
    <div class="card-header">
        <div class="card-icon">🍽️</div>
        <h2>Create Account</h2>
        <p>Join FoodApp and start ordering delicious food</p>
    </div>

    <% if ("duplicate".equals(regError)) { %>
    <div class="error-banner">⚠️ This email is already registered. Try logging in.</div>
    <% } else if ("fail".equals(regError)) { %>
    <div class="error-banner">⚠️ Registration failed. Please try again.</div>
    <% } %>

    <form id="regForm" action="RegisterServlet" method="post" onsubmit="return validateForm()">

        <!-- Name -->
        <div class="field">
            <label>Full Name</label>
            <div class="field-wrap">
                <span class="field-icon">👤</span>
                <input type="text" id="name" name="name"
                       placeholder="Enter your full name"
                       oninput="validateName()" required>
            </div>
        </div>

        <!-- Email -->
        <div class="field">
            <label>Email Address</label>
            <div class="field-wrap">
                <span class="field-icon">📧</span>
                <input type="email" id="email" name="email"
                       placeholder="you@example.com"
                       oninput="validateEmail()" required>
            </div>
        </div>

        <!-- Password -->
        <div class="field">
            <label>Password</label>
            <div class="field-wrap">
                <span class="field-icon">🔑</span>
                <input type="password" id="password" name="password"
                       placeholder="Create a strong password"
                       oninput="checkStrength(); validateConfirm()" required>
                <span class="toggle-pw" onclick="togglePw('password', this)">👁️</span>
            </div>
            <div class="strength-bar">
                <div class="strength-seg" id="s1"></div>
                <div class="strength-seg" id="s2"></div>
                <div class="strength-seg" id="s3"></div>
                <div class="strength-seg" id="s4"></div>
            </div>
            <div class="strength-label" id="slabel">Enter a password</div>
        </div>

        <!-- Confirm Password -->
        <div class="field">
            <label>Confirm Password</label>
            <div class="field-wrap">
                <span class="field-icon">🔒</span>
                <input type="password" id="confirmPw" name="confirmPw"
                       placeholder="Re-enter your password"
                       oninput="validateConfirm()" required>
                <span class="toggle-pw" onclick="togglePw('confirmPw', this)">👁️</span>
            </div>
            <div class="match-hint" id="matchHint"></div>
        </div>

        <button type="submit" class="btn-register">🚀 Create My Account</button>
    </form>

    <div class="footer-link">
        Already have an account? <a href="login.jsp">Login here</a>
    </div>
</div>

<script>
    function togglePw(id, el) {
        var inp = document.getElementById(id);
        inp.type = inp.type === 'password' ? 'text' : 'password';
        el.textContent = inp.type === 'password' ? '👁️' : '🙈';
    }

    function validateName() {
        var v = document.getElementById('name');
        v.classList.toggle('valid',   v.value.trim().length >= 2);
        v.classList.toggle('invalid', v.value.trim().length < 2 && v.value.length > 0);
    }

    function validateEmail() {
        var v = document.getElementById('email');
        var ok = /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(v.value);
        v.classList.toggle('valid',   ok);
        v.classList.toggle('invalid', !ok && v.value.length > 0);
    }

    function checkStrength() {
        var pw = document.getElementById('password').value;
        var score = 0;
        if (pw.length >= 6)              score++;
        if (pw.length >= 10)             score++;
        if (/[A-Z]/.test(pw) && /[0-9]/.test(pw)) score++;
        if (/[^A-Za-z0-9]/.test(pw))    score++;

        var colors  = ['#ff4757','#ffa502','#1e90ff','#2ed573'];
        var labels  = ['Weak','Fair','Good','Strong 💪'];
        var segs = ['s1','s2','s3','s4'];
        segs.forEach(function(id, i) {
            document.getElementById(id).style.background = i < score ? colors[score-1] : 'rgba(255,255,255,0.1)';
        });
        document.getElementById('slabel').textContent = score > 0 ? labels[score-1] : 'Enter a password';
        document.getElementById('slabel').style.color = score > 0 ? colors[score-1] : 'rgba(255,255,255,0.4)';
    }

    function validateConfirm() {
        var pw  = document.getElementById('password').value;
        var cpw = document.getElementById('confirmPw');
        var hint = document.getElementById('matchHint');
        if (cpw.value.length === 0) { hint.textContent = ''; return; }
        if (pw === cpw.value) {
            hint.textContent = '✔ Passwords match';
            hint.className = 'match-hint ok';
            cpw.classList.add('valid'); cpw.classList.remove('invalid');
        } else {
            hint.textContent = '✖ Passwords do not match';
            hint.className = 'match-hint fail';
            cpw.classList.add('invalid'); cpw.classList.remove('valid');
        }
    }

    function validateForm() {
        var name = document.getElementById('name').value.trim();
        var email = document.getElementById('email').value;
        var pw    = document.getElementById('password').value;
        var cpw   = document.getElementById('confirmPw').value;
        if (name.length < 2) { alert('Please enter your full name.'); return false; }
        if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) { alert('Please enter a valid email address.'); return false; }
        if (pw.length < 6)   { alert('Password must be at least 6 characters.'); return false; }
        if (pw !== cpw)      { alert('Passwords do not match.'); return false; }
        return true;
    }
</script>

</body>
</html>