<%@ page import="java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%
    // ── Session Guard ──────────────────────────────────────────
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    Integer orderId    = (Integer) request.getAttribute("orderId");
    if (orderId == null) {
        response.sendRedirect("OrderHistoryServlet");
        return;
    }

    Double orderTotal  = (Double) request.getAttribute("orderTotal");
    String orderStatus = (String) request.getAttribute("orderStatus");
    String orderItems  = (String) request.getAttribute("orderItems");
    String orderAddr   = (String) request.getAttribute("orderAddr");
    String orderPay    = (String) request.getAttribute("orderPay");
    String orderName   = (String) request.getAttribute("orderName");

    // Determine step index: 1-Pending, 2-Preparing, 3-On the Way, 4-Delivered
    int currentStep = 1;
    if ("Preparing".equalsIgnoreCase(orderStatus)) currentStep = 2;
    else if ("On the Way".equalsIgnoreCase(orderStatus)) currentStep = 3;
    else if ("Delivered".equalsIgnoreCase(orderStatus)) currentStep = 4;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tracking Order #<%= orderId %> — FoodApp</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: 'Outfit', sans-serif;
            background: linear-gradient(135deg, #0f172a 0%, #020617 100%);
            min-height: 100vh;
            color: #f8fafc;
            display: flex;
            flex-direction: column;
            align-items: center;
            padding: 40px 20px 100px;
        }

        .track-container { width: 100%; max-width: 600px; }

        .header { display: flex; align-items: center; justify-content: space-between; margin-bottom: 40px; }
        .back-btn { background: rgba(255,255,255,0.06); border: 1px solid rgba(255,255,255,0.1); padding: 10px 16px; border-radius: 12px; color: #fff; text-decoration: none; font-size: 14px; font-weight: 600; }
        .back-btn:hover { background: rgba(255,255,255,0.1); }

        .order-id { font-size: 14px; font-weight: 800; color: rgba(255,255,255,0.4); text-transform: uppercase; letter-spacing: 1px; }

        /* ── Progress Stepper ── */
        .stepper { display: flex; justify-content: space-between; position: relative; margin: 60px 0; }
        .stepper::before {
            content: ''; position: absolute; top: 20px; left: 0; width: 100%; height: 3px;
            background: rgba(255,255,255,0.08); z-index: 1;
        }
        .progress-line {
            position: absolute; top: 20px; left: 0; height: 3px;
            background: linear-gradient(90deg, #FF416C, #FF4B2B);
            z-index: 2; transition: width 0.8s cubic-bezier(0.16, 1, 0.3, 1);
            width: <%= ((currentStep - 1) * 33.33) %>%;
        }

        .step {
            position: relative; z-index: 3; display: flex; flex-direction: column; align-items: center; gap: 12px;
            width: 80px;
        }
        .step-icon {
            width: 44px; height: 44px; border-radius: 50%; background: #1e293b;
            display: flex; align-items: center; justify-content: center; font-size: 18px;
            border: 3px solid #1e293b; transition: 0.3s;
        }
        .step.done .step-icon { background: #22c55e; border-color: #22c55e; color: #fff; }
        .step.active .step-icon { background: #fff; border-color: #FF4757; color: #FF4757; box-shadow: 0 0 15px rgba(255,71,87,0.4); animation: pulseStep 2s infinite; }
        .step.pending .step-icon { color: rgba(255,255,255,0.2); }

        .step-label { font-size: 11px; font-weight: 700; text-transform: uppercase; color: rgba(255,255,255,0.3); text-align: center; }
        .step.done .step-label { color: #22c55e; }
        .step.active .step-label { color: #fff; }

        @keyframes pulseStep {
            0%   { box-shadow: 0 0 0 0 rgba(255,71,87,0.4); }
            70%  { box-shadow: 0 0 0 10px rgba(255,71,87,0); }
            100% { box-shadow: 0 0 0 0 rgba(255,71,87,0); }
        }

        /* ── Details Cards ── */
        .card { background: rgba(255,255,255,0.04); border: 1px solid rgba(255,255,255,0.08); border-radius: 24px; padding: 30px; margin-bottom: 20px; animation: slideUp 0.6s ease; }
        .card-title { font-size: 16px; font-weight: 800; color: #fff; margin-bottom: 20px; display: flex; align-items: center; gap: 8px; }
        .card-title::after { content: ''; flex: 1; height: 1px; background: rgba(255,255,255,0.08); }

        .detail-row { display: flex; gap: 16px; margin-bottom: 18px; }
        .detail-row:last-child { margin-bottom: 0; }
        .detail-icon { font-size: 20px; opacity: 0.8; }
        .detail-content label { display: block; font-size: 11px; font-weight: 700; text-transform: uppercase; color: rgba(255,255,255,0.4); margin-bottom: 2px; }
        .detail-content p { font-size: 15px; font-weight: 600; color: #fff; line-height: 1.4; }

        .items-list { background: rgba(255,255,255,0.03); border-radius: 14px; padding: 15px; font-size: 14px; color: rgba(255,255,255,0.7); font-weight: 600; line-height: 1.6; }

        .refresh-notice { text-align: center; color: rgba(255,255,255,0.3); font-size: 13px; font-weight: 600; margin-top: 10px; }

        @keyframes slideUp { from { opacity: 0; transform: translateY(20px); } to { opacity: 1; transform: translateY(0); } }
    </style>
</head>
<body>

<div class="track-container">
    <div class="header">
        <a href="OrderHistoryServlet" class="back-btn">← My Orders</a>
        <div class="order-id">ORD-<%= orderId %></div>
    </div>

    <div style="text-align: center; margin-bottom: 10px;">
        <h1 style="font-size: 36px; font-weight: 800; color: #fff;"><%= orderStatus %>...</h1>
        <p style="color: rgba(255,255,255,0.4); font-weight: 600;">Hang tight, we're on it!</p>
    </div>

    <!-- Stepper -->
    <div class="stepper">
        <div class="progress-line"></div>
        
        <div class="step <%= currentStep >= 1 ? (currentStep > 1 ? "done" : "active") : "pending" %>">
            <div class="step-icon"><%= currentStep > 1 ? "✓" : "📝" %></div>
            <div class="step-label">Placed</div>
        </div>
        
        <div class="step <%= currentStep >= 2 ? (currentStep > 2 ? "done" : "active") : "pending" %>">
            <div class="step-icon"><%= currentStep > 2 ? "✓" : "👨‍🍳" %></div>
            <div class="step-label">Preparing</div>
        </div>
        
        <div class="step <%= currentStep >= 3 ? (currentStep > 3 ? "done" : "active") : "pending" %>">
            <div class="step-icon"><%= currentStep > 3 ? "✓" : "🛵" %></div>
            <div class="step-label">On Way</div>
        </div>
        
        <div class="step <%= currentStep >= 4 ? (currentStep > 4 ? "done" : "active") : "pending" %>">
            <div class="step-icon"><%= currentStep >= 4 ? "⭐" : "🏠" %></div>
            <div class="step-label">Arrived</div>
        </div>
    </div>

    <div class="card">
        <div class="card-title">📦 Order Summary</div>
        <div class="items-list"><%= orderItems %></div>
        <div style="display:flex; justify-content:space-between; margin-top:20px; font-weight:800; font-size:18px;">
            <span style="color:rgba(255,255,255,0.4)">Total Paid</span>
            <span style="color:#fff;">₹<%= orderTotal %>0</span>
        </div>
    </div>

    <div class="card">
        <div class="card-title">📍 Delivery Details</div>
        <div class="detail-row">
            <div class="detail-icon">👤</div>
            <div class="detail-content">
                <label>Receiver</label>
                <p><%= orderName %></p>
            </div>
        </div>
        <div class="detail-row">
            <div class="detail-icon">🏠</div>
            <div class="detail-content">
                <label>Address</label>
                <p><%= orderAddr %></p>
            </div>
        </div>
        <div class="detail-row">
            <div class="detail-icon">💳</div>
            <div class="detail-content">
                <label>Payment Mode</label>
                <p><%= orderPay %></p>
            </div>
        </div>
    </div>

    <div class="refresh-notice" id="pollNotice">
        🔄 Auto-updating every 10 seconds...
    </div>
</div>

<script>
// ── Live Status Polling ────────────────────────────────────────────
var orderId    = <%= orderId %>;
var currentStep = <%= currentStep %>;
var statusLabels = ['Pending', 'Preparing', 'On the Way', 'Delivered'];

function pollStatus() {
    var xhr = new XMLHttpRequest();
    xhr.open('GET', 'OrderHistoryServlet?trackId=' + orderId + '&format=json', true);
    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4 && xhr.status === 200) {
            try {
                var data = JSON.parse(xhr.responseText);
                var status = data.status;
                var step = 1;
                if (status === 'Preparing')   step = 2;
                if (status === 'On the Way')  step = 3;
                if (status === 'Delivered')   step = 4;

                if (step !== currentStep) {
                    // Status changed — reload to re-render stepper
                    window.location.reload();
                } else {
                    document.getElementById('pollNotice').textContent = '🔄 Last checked: ' + new Date().toLocaleTimeString();
                }
            } catch(e) {}
        }
    };
    xhr.send();
}

// Poll every 10 seconds
setInterval(pollStatus, 10000);
</script>

</body>
</html>
