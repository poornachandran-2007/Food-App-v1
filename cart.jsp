<%@ page import="java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%
    // ── Session Guard ──────────────────────────────────────────
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    Map<String, Integer> cart   = (Map<String, Integer>) session.getAttribute("cart");
    Map<String, Integer> prices = new HashMap<>();
    prices.put("VegPizza", 199); prices.put("Burger", 129);  prices.put("Pasta", 149);
    prices.put("FriedRice", 169); prices.put("Sandwich", 99); prices.put("Noodles", 139);
    prices.put("Sushi", 249);    prices.put("Tacos", 179);   prices.put("Salad", 119);
    prices.put("Steak", 399);
    prices.put("MasalaDosa", 80);     prices.put("IdliSambar", 50);    prices.put("MeduVada", 40);
    prices.put("VenPongal", 70);      prices.put("ChettinadChicken", 220); prices.put("FilterCoffee", 30);
    prices.put("MalabarParotta", 50); prices.put("KothuParotta", 120);
    prices.put("EggFriedRice", 150);  prices.put("ChickenFriedRice", 180);
    prices.put("EggNoodles", 150);    prices.put("ChickenNoodles", 180);
    prices.put("SouthIndianMeals", 180); prices.put("SambarRice", 90);
    prices.put("CurdRice", 70);       prices.put("ChickenBiryani", 200); prices.put("Chicken65", 160);

    // Food images map
    Map<String, String> images = new HashMap<>();
    images.put("VegPizza","pizza.jpg");   images.put("Burger","burger.jpg");
    images.put("Pasta","pasta.jpg");      images.put("FriedRice","friedrice.jpg");
    images.put("Sandwich","sandwich.jpg"); images.put("Noodles","noodles.jpg");
    images.put("Sushi","sushi.jpg");      images.put("Tacos","tacos.jpg");
    images.put("Salad","salad.jpg");      images.put("Steak","steak.jpg");
    images.put("MasalaDosa","dosa.jpg");  images.put("IdliSambar","idli.jpg");
    images.put("MeduVada","vada.jpg");    images.put("VenPongal","pongal.jpg");
    images.put("ChettinadChicken","chettinad.jpg"); images.put("FilterCoffee","coffee.jpg");
    images.put("MalabarParotta","parotta.jpg"); images.put("KothuParotta","kothu.jpg");
    images.put("EggFriedRice","egg_fr.jpg");    images.put("ChickenFriedRice","chk_fr.jpg");
    images.put("EggNoodles","egg_nd.jpg");      images.put("ChickenNoodles","chk_nd.jpg");
    images.put("SouthIndianMeals","meals.jpg"); images.put("SambarRice","s_rice.jpg");
    images.put("CurdRice","c_rice.jpg");        images.put("ChickenBiryani","burger.jpg");
    images.put("Chicken65","friedrice.jpg");

    int total = 0;
    int itemCount = 0;
    if (cart != null) {
        for (Map.Entry<String, Integer> e : cart.entrySet()) {
            if (e.getValue() > 0) {
                total     += prices.getOrDefault(e.getKey(), 0) * e.getValue();
                itemCount += e.getValue();
            }
        }
    }

    // Delivery fee logic
    int deliveryFee = (total > 0 && total < 300) ? 40 : 0;
    int grandTotal  = total + deliveryFee;

    String userEmail = (String) session.getAttribute("user");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Your Cart — FoodApp</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        body {
            font-family: 'Outfit', sans-serif;
            background: linear-gradient(180deg, #0f1a2b 0%, #0a0d14 100%);
            min-height: 100vh;
            color: #e8eaf0;
        }

        /* ── Navbar ── */
        .navbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 15px 30px;
            background: rgba(15, 26, 43, 0.85);
            backdrop-filter: blur(15px);
            border-bottom: 1px solid rgba(255,255,255,0.08);
            font-size: 22px;
            font-weight: 800;
            position: sticky;
            top: 0;
            z-index: 1000;
        }
        .navbar a {
            color: rgba(255,255,255,0.55);
            text-decoration: none;
            font-size: 14px;
            font-weight: 600;
            transition: color 0.2s;
        }
        .navbar a:hover { color: #FF4757; }
        .brand { background: linear-gradient(135deg,#FF416C,#FF4B2B); -webkit-background-clip:text; -webkit-text-fill-color:transparent; background-clip:text; }

        /* ── Page Wrapper ── */
        .page-wrap {
            max-width: 1100px;
            margin: 36px auto;
            padding: 0 20px 80px;
            display: grid;
            grid-template-columns: 1fr 360px;
            gap: 28px;
        }

        /* ── Section Titles ── */
        .section-title {
            font-size: 20px;
            font-weight: 800;
            color: #fff;
            margin-bottom: 18px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .section-title .count {
            background: linear-gradient(135deg,#FF416C,#FF4B2B);
            color: #fff;
            font-size: 12px;
            font-weight: 800;
            padding: 3px 10px;
            border-radius: 20px;
        }

        /* ── Cart Items Panel ── */
        .cart-panel { display: flex; flex-direction: column; gap: 14px; }

        .cart-item {
            display: flex;
            align-items: center;
            gap: 16px;
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.09);
            border-radius: 18px;
            padding: 16px 20px;
            transition: background 0.2s, transform 0.2s;
            animation: slideUp 0.5s ease;
        }
        .cart-item:hover {
            background: rgba(255,255,255,0.08);
            transform: translateX(4px);
        }
        .cart-item img {
            width: 72px;
            height: 72px;
            object-fit: cover;
            border-radius: 12px;
            flex-shrink: 0;
            box-shadow: 0 4px 12px rgba(0,0,0,0.3);
        }
        .item-info { flex: 1; }
        .item-name  { font-size: 17px; font-weight: 700; color: #fff; margin-bottom: 4px; }
        .item-price { font-size: 14px; color: rgba(255,255,255,0.45); font-weight: 500; }

        /* Qty controls */
        .qty-ctrl {
            display: flex;
            align-items: center;
            gap: 10px;
            background: rgba(255,255,255,0.06);
            border: 1px solid rgba(255,255,255,0.12);
            border-radius: 12px;
            padding: 6px 12px;
        }
        .qty-ctrl a { text-decoration: none; }
        .qty-btn {
            width: 28px; height: 28px;
            border-radius: 8px;
            background: rgba(255,255,255,0.08);
            border: 1px solid rgba(255,255,255,0.15);
            color: #fff;
            font-size: 16px;
            font-weight: 700;
            cursor: pointer;
            display: flex; align-items: center; justify-content: center;
            transition: background 0.2s, border-color 0.2s;
            text-decoration: none;
            line-height: 1;
            padding: 0;
        }
        .qty-btn:hover {
            background: rgba(255,71,87,0.2);
            border-color: #FF4757;
            color: #FF4757;
        }
        .qty-num {
            font-size: 17px;
            font-weight: 800;
            color: #fff;
            min-width: 22px;
            text-align: center;
        }

        /* Subtotal + remove */
        .item-right { text-align: right; flex-shrink: 0; }
        .item-subtotal {
            font-size: 20px;
            font-weight: 800;
            color: #FF4757;
            margin-bottom: 8px;
        }
        .remove-link {
            font-size: 12px;
            color: rgba(255,255,255,0.3);
            text-decoration: none;
            font-weight: 600;
            transition: color 0.2s;
            cursor: pointer;
            border: none;
            background: none;
            font-family: inherit;
            padding: 0;
        }
        .remove-link:hover { color: #FF4757; }

        /* Empty cart */
        .empty-cart {
            text-align: center;
            padding: 60px 20px;
            color: rgba(255,255,255,0.35);
        }
        .empty-cart .icon { font-size: 60px; display: block; margin-bottom: 16px; }
        .empty-cart p { font-size: 16px; margin-bottom: 24px; }
        .btn-browse {
            display: inline-block;
            padding: 12px 28px;
            background: linear-gradient(135deg,#FF416C,#FF4B2B);
            color: #fff;
            border-radius: 12px;
            text-decoration: none;
            font-weight: 700;
            font-size: 15px;
            transition: opacity 0.2s, transform 0.2s;
        }
        .btn-browse:hover { opacity: 0.88; transform: translateY(-2px); }

        /* ── Order Summary Panel ── */
        .summary-panel {
            position: sticky;
            top: 90px;
            height: fit-content;
        }
        .summary-card {
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.10);
            border-radius: 22px;
            padding: 28px 26px;
            animation: slideUp 0.55s ease;
        }
        .summary-title {
            font-size: 18px;
            font-weight: 800;
            color: #fff;
            margin-bottom: 22px;
            padding-bottom: 14px;
            border-bottom: 1px solid rgba(255,255,255,0.08);
        }
        .summary-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 14px;
            color: rgba(255,255,255,0.6);
            margin-bottom: 12px;
            font-weight: 500;
        }
        .summary-row strong { color: #fff; font-weight: 700; }
        .summary-divider {
            border: none;
            border-top: 1px dashed rgba(255,255,255,0.12);
            margin: 16px 0;
        }
        .summary-total {
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 20px;
            font-weight: 800;
            margin-bottom: 22px;
        }
        .summary-total .amount {
            background: linear-gradient(135deg,#FF416C,#FF4B2B);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }
        .delivery-tag {
            display: inline-flex;
            align-items: center;
            gap: 4px;
            font-size: 12px;
            font-weight: 700;
            padding: 3px 10px;
            border-radius: 20px;
        }
        .delivery-tag.free { background: rgba(46,213,115,0.15); color: #2ed573; border: 1px solid rgba(46,213,115,0.25); }
        .delivery-tag.paid { background: rgba(255,165,2,0.15); color: #ffa502; border: 1px solid rgba(255,165,2,0.25); }

        /* Place Order button */
        .btn-place-order {
            display: block;
            width: 100%;
            padding: 16px;
            background: linear-gradient(135deg,#FF416C 0%,#FF4B2B 100%);
            color: #fff;
            border: none;
            border-radius: 14px;
            font-size: 17px;
            font-weight: 800;
            font-family: 'Outfit', sans-serif;
            cursor: pointer;
            text-decoration: none;
            text-align: center;
            transition: opacity 0.2s, transform 0.2s, box-shadow 0.2s;
            box-shadow: 0 8px 28px rgba(255,65,108,0.35);
            letter-spacing: 0.3px;
        }
        .btn-place-order:hover {
            opacity: 0.9;
            transform: translateY(-2px);
            box-shadow: 0 12px 35px rgba(255,65,108,0.5);
        }
        .btn-empty-cart {
            display: block;
            width: 100%;
            margin-top: 10px;
            padding: 12px;
            background: transparent;
            color: rgba(255,255,255,0.4);
            border: 1px solid rgba(255,255,255,0.12);
            border-radius: 12px;
            font-size: 14px;
            font-weight: 600;
            font-family: 'Outfit', sans-serif;
            cursor: pointer;
            text-decoration: none;
            text-align: center;
            transition: border-color 0.2s, color 0.2s;
        }
        .btn-empty-cart:hover { border-color: #FF4757; color: #FF4757; }

        /* Secure badges */
        .secure-badges {
            display: flex;
            justify-content: center;
            gap: 16px;
            margin-top: 18px;
        }
        .badge-item {
            font-size: 11px;
            color: rgba(255,255,255,0.3);
            font-weight: 600;
            display: flex;
            align-items: center;
            gap: 4px;
        }

        @keyframes slideUp {
            from { opacity: 0; transform: translateY(20px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        /* Responsive */
        @media (max-width: 768px) {
            .page-wrap { grid-template-columns: 1fr; }
            .summary-panel { position: static; }
        }
    </style>
</head>
<body>

<!-- Navbar -->
<nav class="navbar">
    <span>🍔 <span class="brand">FoodApp</span></span>
    <a href="hotels.jsp">← Continue Shopping</a>
</nav>

<div class="page-wrap">

    <!-- ── Left: Cart Items ── -->
    <div>
        <div class="section-title">
            🛒 Your Cart
            <% if (itemCount > 0) { %>
            <span class="count"><%= itemCount %> item<%= itemCount != 1 ? "s" : "" %></span>
            <% } %>
        </div>

        <div class="cart-panel">
        <% if (cart == null || itemCount == 0) { %>
            <div class="empty-cart">
                <span class="icon">🛒</span>
                <p>Your cart is empty.<br>Add some delicious items to get started!</p>
                <a href="hotels.jsp" class="btn-browse">Browse Restaurants</a>
            </div>
        <% } else {
            for (Map.Entry<String, Integer> entry : cart.entrySet()) {
                String item = entry.getKey();
                int qty = entry.getValue();
                if (qty <= 0) continue;
                int price    = prices.getOrDefault(item, 0);
                int subtotal = price * qty;
                String img   = images.getOrDefault(item, "pizza.jpg");
        %>
            <div class="cart-item">
                <img src="<%= request.getContextPath() %>/images/<%= img %>" alt="<%= item %>">
                <div class="item-info">
                    <div class="item-name"><%= item %></div>
                    <div class="item-price">₹<%= price %> per item</div>
                </div>
                <div class="qty-ctrl">
                    <a href="update.jsp?item=<%= item %>&action=dec" class="qty-btn">−</a>
                    <span class="qty-num"><%= qty %></span>
                    <a href="update.jsp?item=<%= item %>&action=inc" class="qty-btn">+</a>
                </div>
                <div class="item-right">
                    <div class="item-subtotal">₹<%= subtotal %></div>
                    <a href="remove.jsp?item=<%= item %>" class="remove-link">✕ Remove</a>
                </div>
            </div>
        <%  }
           } %>
        </div>
    </div>

    <!-- ── Right: Order Summary ── -->
    <div class="summary-panel">
        <div class="summary-card">
            <div class="summary-title">📋 Order Summary</div>

            <div class="summary-row">
                <span>Subtotal</span>
                <strong>₹<%= total %></strong>
            </div>
            <div class="summary-row">
                <span>Delivery Fee</span>
                <% if (deliveryFee == 0) { %>
                    <span class="delivery-tag free">✔ FREE</span>
                <% } else { %>
                    <span class="delivery-tag paid">₹<%= deliveryFee %></span>
                <% } %>
            </div>
            <% if (deliveryFee > 0) { %>
            <div class="summary-row" style="font-size:12px; color:rgba(255,165,2,0.7);">
                <span>💡 Add ₹<%= 300 - total %> more for free delivery</span>
            </div>
            <% } %>

            <hr class="summary-divider">

            <div class="summary-total">
                <span>Grand Total</span>
                <span class="amount">₹<%= grandTotal %></span>
            </div>

            <% if (total > 0) { %>
            <a href="checkout.jsp" class="btn-place-order">
                🚀 Proceed to Checkout
            </a>
            <a href="remove.jsp?clear=all" class="btn-empty-cart">🗑 Empty Cart</a>
            <% } else { %>
            <a href="hotels.jsp" class="btn-place-order">Browse Menu</a>
            <% } %>

            <div class="secure-badges">
                <span class="badge-item">🔒 Secure</span>
                <span class="badge-item">⚡ Fast Delivery</span>
                <span class="badge-item">✅ Guaranteed</span>
            </div>
        </div>
    </div>

</div>

</body>
</html>