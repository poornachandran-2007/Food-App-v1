<%@ page import="java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%
    // ── Session Guard ──────────────────────────────────────────
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    List<Map<String, Object>> orders = (List<Map<String, Object>>) request.getAttribute("ordersList");
    if (orders == null) {
        // Direct access fallback
        response.sendRedirect("OrderHistoryServlet");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Orders — FoodApp</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: 'Outfit', sans-serif;
            background: linear-gradient(180deg, #0f172a 0%, #020617 100%);
            min-height: 100vh;
            color: #f8fafc;
            padding-bottom: 80px;
        }

        /* ── Navbar ── */
        .navbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 15px 30px;
            background: rgba(15, 23, 42, 0.8);
            backdrop-filter: blur(15px);
            border-bottom: 1px solid rgba(255,255,255,0.08);
            position: sticky; top: 0; z-index: 1000;
        }
        .brand { background: linear-gradient(135deg,#FF416C,#FF4B2B); -webkit-background-clip:text; -webkit-text-fill-color:transparent; background-clip:text; font-size: 22px; font-weight: 800; }
        .back-home { color: rgba(255,255,255,0.5); text-decoration: none; font-size: 14px; font-weight: 600; transition: color 0.2s; }
        .back-home:hover { color: #FF4757; }

        .page-header { max-width: 900px; margin: 40px auto 20px; padding: 0 20px; }
        .page-header h1 { font-size: 32px; font-weight: 800; color: #fff; letter-spacing: -0.5px; }
        .page-header p { color: rgba(255,255,255,0.4); margin-top: 4px; font-size: 15px; }

        /* ── Orders List ── */
        .orders-container { max-width: 900px; margin: 0 auto; padding: 0 20px; display: flex; flex-direction: column; gap: 16px; }
        
        .order-card {
            background: rgba(255, 255, 255, 0.04);
            border: 1px solid rgba(255, 255, 255, 0.08);
            border-radius: 20px;
            padding: 24px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            transition: transform 0.2s, background 0.2s;
            animation: slideUp 0.5s ease backwards;
        }
        .order-card:hover { background: rgba(255, 255, 255, 0.07); transform: translateY(-2px); }

        .order-info { flex: 1; }
        .order-meta { display: flex; align-items: center; gap: 12px; margin-bottom: 8px; }
        .order-id { font-size: 13px; font-weight: 800; color: rgba(255,255,255,0.4); text-transform: uppercase; background: rgba(255,255,255,0.06); padding: 2px 8px; border-radius: 6px; }
        .order-status { font-size: 11px; font-weight: 800; text-transform: uppercase; padding: 4px 10px; border-radius: 20px; letter-spacing: 0.5px; }
        
        /* Status Colors */
        .status-pending   { background: rgba(255, 165, 2, 0.15); color: #ffa502; border: 1px solid rgba(255,165,2,0.3); }
        .status-preparing { background: rgba(59, 130, 246, 0.15); color: #60a5fa; border: 1px solid rgba(59,130,246,0.3); }
        .status-onway     { background: rgba(168, 85, 247, 0.15); color: #c084fc; border: 1px solid rgba(168,85,247,0.3); }
        .status-delivered { background: rgba(34, 197, 94, 0.15);  color: #4ade80; border: 1px solid rgba(34,197,94,0.3); }

        .order-items { font-size: 16px; font-weight: 700; color: #fff; margin-bottom: 4px; }
        .order-addr  { font-size: 13px; color: rgba(255,255,255,0.35); }

        .order-right { text-align: right; display: flex; flex-direction: column; align-items: flex-end; gap: 12px; }
        .order-price { font-size: 20px; font-weight: 800; color: #fff; }
        
        .btn-track {
            padding: 10px 20px; background: linear-gradient(135deg, #FF416C, #FF4B2B);
            color: #fff; text-decoration: none; border-radius: 12px; font-size: 13px; font-weight: 800;
            box-shadow: 0 4px 15px rgba(255, 65, 108, 0.3); transition: 0.2s;
        }
        .btn-track:hover { transform: scale(1.05); box-shadow: 0 6px 20px rgba(255, 65, 108, 0.4); }

        /* ── Empty State ── */
        .empty-orders { text-align: center; padding: 100px 20px; opacity: 0.4; }
        .empty-orders span { font-size: 60px; display: block; margin-bottom: 20px; }
        .empty-orders p { font-size: 18px; font-weight: 600; }

        @keyframes slideUp { from { opacity: 0; transform: translateY(20px); } to { opacity: 1; transform: translateY(0); } }

        @media (max-width: 600px) {
            .order-card { flex-direction: column; align-items: flex-start; gap: 20px; }
            .order-right { width: 100%; flex-direction: row; justify-content: space-between; align-items: center; border-top: 1px solid rgba(255,255,255,0.05); padding-top: 15px; }
        }
    </style>
</head>
<body>

<nav class="navbar">
    <div class="brand">🍔 FoodApp</div>
    <div style="display:flex; gap:16px; align-items:center;">
        <a href="ProfileServlet" class="back-home">👤 Profile</a>
        <a href="hotels.jsp" class="back-home">Back to Menu</a>
    </div>
</nav>

<div class="page-header">
    <h1>My Orders</h1>
    <p>Viewing your recent culinary journey</p>
</div>

<div class="orders-container">
    <% if (orders.isEmpty()) { %>
        <div class="empty-orders">
            <span>🍕</span>
            <p>You haven't placed any orders yet!</p>
            <a href="hotels.jsp" class="btn-track" style="margin-top:20px; display:inline-block;">Order Now</a>
        </div>
    <% } else {
        int delay = 0;
        for (Map<String, Object> o : orders) {
            String status = (String) o.get("status");
            String statusClass = "status-" + status.toLowerCase().replace(" ", "");
    %>
    <div class="order-card" style="animation-delay: <%= delay %>ms">
        <div class="order-info">
            <div class="order-meta">
                <span class="order-id">#ORD-<%= o.get("id") %></span>
                <span class="order-status <%= statusClass %>"><%= status %></span>
            </div>
            <div class="order-items"><%= o.get("items") %></div>
            <div class="order-addr">📍 <%= o.get("address") %></div>
        </div>
        <div class="order-right">
            <div class="order-price">₹<%= o.get("total") %></div>
            <div style="display:flex; gap:8px; flex-wrap:wrap; justify-content:flex-end;">
                <a href="OrderHistoryServlet?trackId=<%= o.get("id") %>" class="btn-track">📦 Track</a>
                <button class="btn-reorder" onclick="reorder('<%= o.get("items") %>')"
                        style="padding:10px 16px; background:rgba(255,255,255,0.07); color:rgba(255,255,255,0.7);
                               border:1px solid rgba(255,255,255,0.15); border-radius:12px; font-size:13px;
                               font-weight:700; cursor:pointer; font-family:inherit; transition:0.2s;"
                        onmouseover="this.style.background='rgba(255,71,87,0.15)';this.style.borderColor='#FF4757';this.style.color='#fff';"
                        onmouseout="this.style.background='rgba(255,255,255,0.07)';this.style.borderColor='rgba(255,255,255,0.15)';this.style.color='rgba(255,255,255,0.7)';"
                >🔁 Reorder</button>
            </div>
        </div>
    </div>
    <% 
            delay += 100;
        } 
    } %>
</div>

<!-- Reorder Toast -->
<div id="reorderToast" style="
    position:fixed; bottom:30px; left:50%; transform:translateX(-50%) translateY(100px);
    background:linear-gradient(135deg,#FF416C,#FF4B2B); color:#fff;
    padding:14px 28px; border-radius:16px; font-size:15px; font-weight:700;
    box-shadow:0 8px 30px rgba(255,65,108,0.4); z-index:9999;
    transition: transform 0.4s cubic-bezier(0.34,1.56,0.64,1), opacity 0.3s ease;
    opacity:0;">Items added to cart! 🛒</div>

<script>
function reorder(itemsSummary) {
    // Parse "ItemA x2, ItemB x1" format
    if (!itemsSummary) { alert('No items found in this order.'); return; }
    var parts = itemsSummary.split(',');
    var dataStr = 'action=bulkAdd';
    var count = 0;
    parts.forEach(function(part) {
        part = part.trim();
        var match = part.match(/^(.+?)\s*[xX](\d+)$/);
        if (match) {
            dataStr += '&' + encodeURIComponent(match[1].trim()) + '=' + match[2];
            count++;
        }
    });

    if (count === 0) { alert('Could not parse order items.'); return; }

    var xhr = new XMLHttpRequest();
    xhr.open('POST', 'CartServlet', true);
    xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4 && xhr.status === 200) {
            // Show toast
            var toast = document.getElementById('reorderToast');
            toast.style.opacity    = '1';
            toast.style.transform  = 'translateX(-50%) translateY(0)';
            setTimeout(function() {
                toast.style.opacity   = '0';
                toast.style.transform = 'translateX(-50%) translateY(100px)';
            }, 3000);
        }
    };
    xhr.send(dataStr);
}
</script>

</body>
</html>
