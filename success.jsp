<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%
    // ── Session Guard ──────────────────────────────────────────
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Pull order details stored by OrderServlet
    Integer orderId    = (Integer) session.getAttribute("lastOrderId");
    Integer orderTotal = (Integer) session.getAttribute("lastOrderTotal");
    String  orderItems = (String)  session.getAttribute("lastOrderItems");
    String  orderAddr  = (String)  session.getAttribute("lastOrderAddr");
    String  orderName  = (String)  session.getAttribute("lastOrderName");
    String  orderPay   = (String)  session.getAttribute("lastOrderPay");

    if (orderId == null) orderId = 0;
    if (orderTotal == null) orderTotal = 0;
    if (orderItems == null) orderItems = "";
    if (orderAddr  == null) orderAddr  = "";
    if (orderName  == null) orderName  = "";
    if (orderPay   == null) orderPay   = "COD";

    String userEmail = (String) session.getAttribute("user");

    // Estimated delivery time
    java.util.Calendar cal = java.util.Calendar.getInstance();
    cal.add(java.util.Calendar.MINUTE, 35);
    int hr  = cal.get(java.util.Calendar.HOUR_OF_DAY);
    int min = cal.get(java.util.Calendar.MINUTE);
    String eta = String.format("%02d:%02d", hr, min);

    // Payment icon
    String payIcon = "💵";
    if ("UPI".equals(orderPay))  payIcon = "📱";
    if ("Card".equals(orderPay)) payIcon = "💳";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Order Confirmed — FoodApp</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        body {
            font-family: 'Outfit', sans-serif;
            background: linear-gradient(180deg, #091a14 0%, #050a08 100%);
            min-height: 100vh;
            color: #e8eaf0;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: flex-start;
            padding: 40px 20px 80px;
        }

        /* ── Confetti burst (CSS only) ── */
        .confetti-wrap {
            position: fixed;
            top: 0; left: 0;
            width: 100%; height: 100%;
            pointer-events: none;
            overflow: hidden;
            z-index: 0;
        }
        .confetti-piece {
            position: absolute;
            width: 10px; height: 14px;
            top: -20px;
            opacity: 0;
            border-radius: 2px;
            animation: confettiFall 3.5s ease-in forwards;
        }
        @keyframes confettiFall {
            0%   { transform: translateY(0) rotate(0deg);   opacity: 1; }
            100% { transform: translateY(105vh) rotate(720deg); opacity: 0; }
        }

        /* ── Success Card ── */
        .success-wrap {
            position: relative;
            z-index: 1;
            width: 100%;
            max-width: 600px;
        }

        /* Animated checkmark */
        .check-circle {
            width: 100px; height: 100px;
            border-radius: 50%;
            background: linear-gradient(135deg, #2ed573, #1abc9c);
            display: flex; align-items: center; justify-content: center;
            font-size: 48px;
            margin: 0 auto 28px;
            box-shadow: 0 0 0 0 rgba(46,213,115,0.4);
            animation: pulse 2s infinite, popIn 0.6s cubic-bezier(0.34,1.56,0.64,1);
        }
        @keyframes popIn {
            from { transform: scale(0); opacity: 0; }
            to   { transform: scale(1); opacity: 1; }
        }
        @keyframes pulse {
            0%   { box-shadow: 0 0 0 0   rgba(46,213,115,0.5); }
            70%  { box-shadow: 0 0 0 20px rgba(46,213,115,0); }
            100% { box-shadow: 0 0 0 0   rgba(46,213,115,0); }
        }

        .success-title {
            font-size: 34px;
            font-weight: 800;
            text-align: center;
            color: #fff;
            margin-bottom: 8px;
            animation: slideUp 0.6s ease 0.2s both;
        }
        .success-sub {
            text-align: center;
            color: rgba(255,255,255,0.5);
            font-size: 16px;
            margin-bottom: 32px;
            animation: slideUp 0.6s ease 0.3s both;
        }
        .success-sub strong { color: #2ed573; }

        /* ── Order Details Card ── */
        .order-card {
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.09);
            border-radius: 22px;
            padding: 28px;
            margin-bottom: 20px;
            animation: slideUp 0.6s ease 0.4s both;
        }
        .order-card-title {
            font-size: 14px;
            font-weight: 700;
            color: rgba(255,255,255,0.4);
            text-transform: uppercase;
            letter-spacing: 0.8px;
            margin-bottom: 18px;
        }

        .detail-row {
            display: flex;
            align-items: flex-start;
            justify-content: space-between;
            gap: 16px;
            padding: 11px 0;
            border-bottom: 1px solid rgba(255,255,255,0.06);
            font-size: 15px;
        }
        .detail-row:last-child { border-bottom: none; }
        .detail-label { color: rgba(255,255,255,0.45); font-weight: 500; white-space: nowrap; }
        .detail-val   { color: #fff; font-weight: 700; text-align: right; }
        .detail-val.green { color: #2ed573; }
        .detail-val.red   { color: #FF4757; }

        /* ETA Box */
        .eta-box {
            background: linear-gradient(135deg, rgba(46,213,115,0.12), rgba(26,188,156,0.12));
            border: 1px solid rgba(46,213,115,0.25);
            border-radius: 18px;
            padding: 22px;
            margin-bottom: 20px;
            text-align: center;
            animation: slideUp 0.6s ease 0.5s both;
        }
        .eta-label { font-size: 13px; color: rgba(255,255,255,0.45); font-weight: 600; margin-bottom: 6px; }
        .eta-time  { font-size: 40px; font-weight: 800; color: #2ed573; line-height: 1; margin-bottom: 4px; }
        .eta-sub   { font-size: 13px; color: rgba(255,255,255,0.4); }

        /* Track Steps */
        .track-steps {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            position: relative;
            margin: 8px 0 0;
        }
        .track-steps::before {
            content: '';
            position: absolute;
            top: 18px;
            left: 10%;
            right: 10%;
            height: 2px;
            background: rgba(255,255,255,0.08);
        }
        .track-step { display: flex; flex-direction: column; align-items: center; gap: 8px; flex: 1; position: relative; z-index: 1; }
        .track-icon {
            width: 38px; height: 38px;
            border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            font-size: 16px;
        }
        .track-icon.done    { background: linear-gradient(135deg,#2ed573,#1abc9c); }
        .track-icon.active  { background: linear-gradient(135deg,#ffa502,#ff6348); animation: pulse2 1.5s infinite; }
        .track-icon.pending { background: rgba(255,255,255,0.08); }
        @keyframes pulse2 {
            0%,100% { box-shadow: 0 0 0 0   rgba(255,165,2,0.5); }
            50%      { box-shadow: 0 0 0 12px rgba(255,165,2,0); }
        }
        .track-label { font-size: 11px; font-weight: 700; color: rgba(255,255,255,0.4); text-align: center; }
        .track-step.done .track-label    { color: #2ed573; }
        .track-step.active .track-label  { color: #ffa502; }

        /* ── Action Buttons ── */
        .actions {
            display: flex;
            gap: 12px;
            margin-top: 20px;
            animation: slideUp 0.6s ease 0.6s both;
        }
        .btn-primary, .btn-secondary {
            flex: 1;
            padding: 15px;
            border-radius: 14px;
            font-size: 15px;
            font-weight: 700;
            font-family: 'Outfit', sans-serif;
            text-align: center;
            text-decoration: none;
            cursor: pointer;
            border: none;
            transition: opacity 0.2s, transform 0.2s;
        }
        .btn-primary {
            background: linear-gradient(135deg,#FF416C,#FF4B2B);
            color: #fff;
            box-shadow: 0 8px 24px rgba(255,65,108,0.3);
        }
        .btn-primary:hover { opacity: 0.9; transform: translateY(-2px); }
        .btn-secondary {
            background: rgba(255,255,255,0.06);
            border: 1px solid rgba(255,255,255,0.12);
            color: rgba(255,255,255,0.7);
        }
        .btn-secondary:hover { background: rgba(255,255,255,0.1); color: #fff; transform: translateY(-2px); }

        @keyframes slideUp {
            from { opacity: 0; transform: translateY(24px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        @media (max-width: 480px) {
            .actions { flex-direction: column; }
        }
    </style>
</head>
<body>

<!-- Confetti burst -->
<div class="confetti-wrap" id="confettiWrap"></div>

<div class="success-wrap">

    <!-- Animated checkmark -->
    <div class="check-circle">✓</div>

    <div class="success-title">Order Confirmed! 🎉</div>
    <div class="success-sub">
        Hey <strong><%= orderName.isEmpty() ? userEmail : orderName %></strong>,<br>
        your order is being prepared with love!
    </div>

    <!-- ETA Box -->
    <div class="eta-box">
        <div class="eta-label">Estimated Delivery Time</div>
        <div class="eta-time"><%= eta %></div>
        <div class="eta-sub">~30–40 minutes · Your food is on its way! 🛵</div>

        <!-- Tracking Steps -->
        <div class="track-steps" style="margin-top: 24px;">
            <div class="track-step done">
                <div class="track-icon done">✓</div>
                <div class="track-label">Order<br>Placed</div>
            </div>
            <div class="track-step active">
                <div class="track-icon active">👨‍🍳</div>
                <div class="track-label">Being<br>Prepared</div>
            </div>
            <div class="track-step pending">
                <div class="track-icon pending">🛵</div>
                <div class="track-label">Out for<br>Delivery</div>
            </div>
            <div class="track-step pending">
                <div class="track-icon pending">🏠</div>
                <div class="track-label">Delivered</div>
            </div>
        </div>
    </div>

    <!-- Order Details -->
    <div class="order-card">
        <div class="order-card-title">Order Details</div>

        <% if (orderId > 0) { %>
        <div class="detail-row">
            <div class="detail-label">Order ID</div>
            <div class="detail-val red">#<%= String.format("%05d", orderId) %></div>
        </div>
        <% } %>

        <% if (!orderItems.isEmpty()) { %>
        <div class="detail-row">
            <div class="detail-label">Items</div>
            <div class="detail-val" style="font-size:13px; font-weight:600; color:rgba(255,255,255,0.7);">
                <%= orderItems %>
            </div>
        </div>
        <% } %>

        <% if (!orderAddr.isEmpty()) { %>
        <div class="detail-row">
            <div class="detail-label">Deliver To</div>
            <div class="detail-val" style="font-size:13px; color:rgba(255,255,255,0.7);">
                <%= orderAddr %>
            </div>
        </div>
        <% } %>

        <div class="detail-row">
            <div class="detail-label">Payment</div>
            <div class="detail-val"><%= payIcon %> <%= orderPay %></div>
        </div>

        <div class="detail-row">
            <div class="detail-label">Amount Paid</div>
            <div class="detail-val green">₹<%= orderTotal %></div>
        </div>

        <div class="detail-row">
            <div class="detail-label">Status</div>
            <div class="detail-val" style="color:#ffa502;">⏳ Pending</div>
        </div>
    </div>

    <!-- Action Buttons -->
    <div class="actions">
        <% if (orderId > 0) { %>
        <a href="OrderHistoryServlet?trackId=<%= orderId %>" class="btn-secondary">📦 Track My Order</a>
        <% } %>
        <a href="hotels.jsp" class="btn-primary">🍔 Order More Food</a>
        <a href="OrderHistoryServlet" class="btn-secondary">📜 All Orders</a>
    </div>

</div>

<script>
// ── Confetti ─────────────────────────────────────────────────────
(function() {
    var colors = ['#FF416C','#FF4B2B','#2ed573','#ffa502','#1e90ff','#a29bfe','#FFD700','#fd79a8'];
    var wrap = document.getElementById('confettiWrap');
    for (var i = 0; i < 80; i++) {
        var p = document.createElement('div');
        p.className = 'confetti-piece';
        p.style.left      = Math.random() * 100 + 'vw';
        p.style.background = colors[Math.floor(Math.random() * colors.length)];
        p.style.animationDelay    = (Math.random() * 2) + 's';
        p.style.animationDuration = (2.5 + Math.random() * 2) + 's';
        p.style.width  = (6 + Math.random() * 10) + 'px';
        p.style.height = (8 + Math.random() * 14) + 'px';
        p.style.borderRadius = Math.random() > 0.5 ? '50%' : '2px';
        wrap.appendChild(p);
    }
    // Remove confetti after animation
    setTimeout(function() { wrap.innerHTML = ''; }, 6000);
})();
</script>

</body>
</html>