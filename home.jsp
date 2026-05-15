<%@ page import="java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<html>
<head>
    <title>FoodApp - Home</title>
    <meta charset="UTF-8">
    <link rel="stylesheet" href="css/style.css">
    <style>
        body {
            background: linear-gradient(180deg, #160a2b 0%, #0f1014 100%) !important;
            background-size: cover;
            background-attachment: fixed;
        }
        .navbar {
            background: rgba(15, 10, 30, 0.8) !important;
            backdrop-filter: blur(15px);
            position: sticky;
            top: 0;
            z-index: 1000 !important;
            border-bottom: 1px solid rgba(255, 255, 255, 0.1) !important;
            box-shadow: 0 4px 30px rgba(0, 0, 0, 0.5) !important;
            color: #FFFFFF !important;
            padding: 15px 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .total {
            text-align: center;
            font-size: 26px;
            margin: 20px;
            font-weight: 800;
            color: #111;
            background: #FFFFFF;
            display: inline-block;
            padding: 15px 40px;
            border-radius: 12px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.4);
            border: 1px solid #EAEAEA;
        }
        .container {
            display: flex;
            flex-wrap: wrap;
            justify-content: center;
            max-width: 1100px;
            margin: 0 auto;
            background: transparent;
            box-shadow: none;
            padding: 0 10px;
            width: auto;
            border: none;
            animation: none;
            min-height: 200px;
        }
        .card {
            width: 240px;
            background: #FFFFFF;
            border: 1px solid #EFEFEF;
            margin: 15px;
            padding: 20px;
            border-radius: 20px;
            box-shadow: 0 10px 30px rgba(0, 0, 0, 0.3);
            text-align: center;
            transition: all 0.35s cubic-bezier(0.25, 0.8, 0.25, 1), opacity 0.3s ease, transform 0.3s ease;
            animation: slideUp 0.6s ease-out;
            position: relative;
        }
        .card.hidden {
            display: none !important;
        }
        .card:hover {
            transform: translateY(-8px);
            box-shadow: 0 15px 40px rgba(0, 0, 0, 0.4);
            border-color: #FFECE8;
        }
        .card img {
            width: 100%;
            height: 160px;
            object-fit: cover;
            border-radius: 14px;
            margin-bottom: 15px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }
        .card h3 {
            margin: 0 0 5px 0;
            font-weight: 700;
            color: #2D3436;
        }
        .price {
            color: #FF4757;
            font-weight: 800;
            font-size: 22px;
            margin: 10px 0;
        }
        .qty {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 15px;
            margin: 15px 0;
            background: #F8F9FA;
            padding: 8px;
            border-radius: 20px;
            border: 1px solid #EAEAEA;
        }
        .qty button {
            padding: 6px 12px;
            margin: 0;
            background: #FFFFFF;
            color: #FF4757;
            border: 2px solid #FF4757;
            border-radius: 15px;
            min-width: 35px;
            font-weight: bold;
            box-shadow: none;
            transition: all 0.2s ease;
        }
        .qty button:hover {
            background: #FFF0F2;
            color: #FF4757;
            transform: none;
            box-shadow: 0 4px 10px rgba(255, 71, 87, 0.1);
        }
        .qty span {
            font-weight: 800;
            font-size: 18px;
            min-width: 20px;
            color: #111;
        }
        .add-to-cart-btn {
            background: linear-gradient(135deg, #FF416C 0%, #FF4B2B 100%);
            box-shadow: 0 8px 30px rgba(255, 75, 43, 0.3);
            border-radius: 12px;
            color: white;
            padding: 14px 20px;
            font-size: 15px;
            width: 100%;
            border: none;
            cursor: pointer;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 1px;
            transition: all 0.3s cubic-bezier(0.25, 0.8, 0.25, 1);
            margin-bottom: 6px;
        }
        .add-to-cart-btn:hover {
            box-shadow: 0 12px 35px rgba(255, 75, 43, 0.4);
            transform: translateY(-3px);
            background: linear-gradient(135deg, #FF416C 0%, #FF4B2B 100%);
        }
        .place-order-btn {
            background: linear-gradient(135deg, #2ed573 0%, #17a34a 100%);
            box-shadow: 0 8px 25px rgba(46, 213, 115, 0.3);
            border-radius: 12px;
            color: white;
            padding: 14px 20px;
            font-size: 15px;
            width: 100%;
            border: none;
            cursor: pointer;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 1px;
            transition: all 0.3s cubic-bezier(0.25, 0.8, 0.25, 1);
        }
        .place-order-btn:hover {
            box-shadow: 0 12px 32px rgba(46, 213, 115, 0.45);
            transform: translateY(-3px);
            background: linear-gradient(135deg, #2ed573 0%, #17a34a 100%);
        }
        .global-actions {
            display: flex;
            justify-content: center;
            gap: 18px;
            flex-wrap: wrap;
            margin: 25px auto;
            max-width: 680px;
        }
        .global-actions .add-to-cart-btn,
        .global-actions .place-order-btn {
            width: 300px;
            font-size: 17px;
            padding: 16px 20px;
        }
        .hotel-title {
            text-align: center;
            color: #FFFFFF;
            font-size: 22px;
            font-weight: 700;
            margin: 18px 0 4px 0;
            letter-spacing: 0.5px;
            text-shadow: 0 0 20px rgba(255,71,87,0.3);
            animation: slideUp 0.5s ease-out;
        }
        .back-link {
            color: rgba(255,255,255,0.6);
            font-size: 14px;
            text-decoration: none;
            margin-left: 10px;
            transition: color 0.2s;
        }
        .back-link:hover { color: #FF4757; }

        /* ── Cart Badge ── */
        .cart-link {
            position: relative;
            color: white;
            text-decoration: none;
            font-size: 22px;
            line-height: 1;
        }
        .cart-badge {
            position: absolute;
            top: -8px;
            right: -10px;
            background: linear-gradient(135deg, #FF416C, #FF4B2B);
            color: #fff;
            font-size: 10px;
            font-weight: 800;
            min-width: 18px;
            height: 18px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 0 4px;
            box-shadow: 0 2px 8px rgba(255,65,108,0.55);
            pointer-events: none;
            transition: transform 0.25s cubic-bezier(0.34,1.56,0.64,1);
        }
        .cart-badge.bump { transform: scale(1.4); }
        .cart-badge[data-count="0"] { display: none; }

        /* ── Search & Filter Bar ── */
        .search-filter-bar {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: center;
            gap: 14px;
            max-width: 900px;
            margin: 20px auto 10px auto;
            padding: 20px 28px;
            background: rgba(255,255,255,0.06);
            border: 1px solid rgba(255,255,255,0.12);
            border-radius: 20px;
            backdrop-filter: blur(12px);
            -webkit-backdrop-filter: blur(12px);
            animation: slideUp 0.5s ease-out;
        }

        /* Search input */
        .search-wrapper {
            position: relative;
            flex: 1 1 220px;
            min-width: 200px;
        }
        .search-wrapper .search-icon {
            position: absolute;
            left: 14px;
            top: 50%;
            transform: translateY(-50%);
            font-size: 16px;
            pointer-events: none;
            color: rgba(255,255,255,0.45);
        }
        #searchInput {
            width: 100%;
            padding: 12px 16px 12px 40px;
            border-radius: 12px;
            border: 1.5px solid rgba(255,255,255,0.15);
            background: rgba(255,255,255,0.08);
            color: #FFFFFF;
            font-size: 15px;
            font-family: 'Outfit', sans-serif;
            font-weight: 500;
            outline: none;
            transition: border-color 0.25s, box-shadow 0.25s, background 0.25s;
            box-sizing: border-box;
            margin: 0;
        }
        #searchInput::placeholder { color: rgba(255,255,255,0.38); }
        #searchInput:focus {
            border-color: #FF4757;
            background: rgba(255,255,255,0.12);
            box-shadow: 0 0 0 3px rgba(255,71,87,0.18);
        }

        /* Sort dropdown */
        #sortSelect {
            padding: 12px 16px;
            border-radius: 12px;
            border: 1.5px solid rgba(255,255,255,0.15);
            background: rgba(255,255,255,0.08);
            color: #FFFFFF;
            font-size: 14px;
            font-family: 'Outfit', sans-serif;
            font-weight: 600;
            outline: none;
            cursor: pointer;
            transition: border-color 0.25s, background 0.25s;
            margin: 0;
            min-width: 160px;
        }
        #sortSelect option { background: #1e1230; color: #fff; }
        #sortSelect:focus {
            border-color: #FF4757;
            background: rgba(255,255,255,0.12);
            box-shadow: 0 0 0 3px rgba(255,71,87,0.18);
        }

        /* Price range */
        .price-filter-group {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 4px;
            min-width: 160px;
        }
        .price-filter-label {
            color: rgba(255,255,255,0.65);
            font-size: 12px;
            font-weight: 600;
            letter-spacing: 0.5px;
            text-transform: uppercase;
        }
        #priceRange {
            -webkit-appearance: none;
            appearance: none;
            width: 100%;
            height: 4px;
            border-radius: 4px;
            background: linear-gradient(90deg, #FF416C, #FF4B2B);
            outline: none;
            cursor: pointer;
            margin: 0;
            border: none;
            box-shadow: none;
        }
        #priceRange::-webkit-slider-thumb {
            -webkit-appearance: none;
            width: 18px;
            height: 18px;
            border-radius: 50%;
            background: linear-gradient(135deg, #FF416C, #FF4B2B);
            box-shadow: 0 2px 8px rgba(255,65,108,0.5);
            cursor: pointer;
            transition: transform 0.2s;
        }
        #priceRange::-webkit-slider-thumb:hover { transform: scale(1.2); }
        #priceRangeVal {
            color: #FF4757;
            font-size: 13px;
            font-weight: 800;
        }

        /* No-results message */
        #noResults {
            display: none;
            width: 100%;
            text-align: center;
            color: rgba(255,255,255,0.5);
            font-size: 18px;
            font-weight: 600;
            padding: 40px 0;
        }
        #noResults span { font-size: 40px; display: block; margin-bottom: 10px; }

        /* Results count badge */
        #resultsCount {
            text-align: center;
            color: rgba(255,255,255,0.45);
            font-size: 13px;
            font-weight: 600;
            margin: 4px 0 0 0;
            letter-spacing: 0.3px;
        }

        /* ── Card Rating Stars ── */
        .card-rating {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 5px;
            margin: 6px 0 8px;
        }
        .card-rating .stars {
            color: #FFD700;
            font-size: 14px;
            letter-spacing: 1px;
            line-height: 1;
        }
        .card-rating .stars.empty { color: #ccc; }
        .card-rating .count {
            font-size: 12px;
            color: #999;
            font-weight: 600;
        }
        /* Reviews button */
        .review-btn {
            display: block;
            width: 100%;
            margin-top: 8px;
            padding: 8px 12px;
            background: transparent;
            border: 1.5px solid #FF4757;
            color: #FF4757;
            border-radius: 10px;
            font-size: 13px;
            font-weight: 700;
            font-family: 'Outfit', sans-serif;
            cursor: pointer;
            text-decoration: none;
            text-align: center;
            transition: background 0.2s, color 0.2s, box-shadow 0.2s;
            box-shadow: none;
        }
        .review-btn:hover {
            background: rgba(255,71,87,0.1);
            transform: none;
            box-shadow: 0 4px 12px rgba(255,71,87,0.2);
        }
    </style>
</head>
<body>

<%
    // Cart count for badge
    java.util.HashMap<String,Integer> _badgeCart =
        (java.util.HashMap<String,Integer>) session.getAttribute("cart");
    int _cartCount = 0;
    if (_badgeCart != null) {
        for (int _q : _badgeCart.values()) { if (_q > 0) _cartCount += _q; }
    }
%>
<%
    // --- Session Guard: must be logged in ---
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // --- Hotel Guard: must select a hotel first ---
    String hotel = request.getParameter("hotel");
    if (hotel == null || hotel.trim().isEmpty()) {
        response.sendRedirect("hotels.jsp");
        return;
    }

    String hotelName;
    String[][] allItems = {
        {"VegPizza",  "pizza.jpg",     "199", "gourmet"},
        {"Burger",    "burger.jpg",    "129", "gourmet"},
        {"Pasta",     "pasta.jpg",     "149", "gourmet"},
        {"FriedRice", "friedrice.jpg", "169", "gourmet"},
        {"Sandwich",  "sandwich.jpg",  "99",  "gourmet"},
        {"Noodles",   "noodles.jpg",   "139", "sushi"},
        {"Sushi",     "sushi.jpg",     "249", "sushi"},
        {"Tacos",     "tacos.jpg",     "179", "mexican"},
        {"Salad",     "salad.jpg",     "119", "steak"},
        {"Steak",     "steak.jpg",     "399", "steak"},
        {"MasalaDosa",      "dosa.jpg",      "80",  "tamilnadu"},
        {"IdliSambar",      "idli.jpg",      "50",  "tamilnadu"},
        {"MeduVada",        "vada.jpg",      "40",  "tamilnadu"},
        {"VenPongal",       "pongal.jpg",    "70",  "tamilnadu"},
        {"ChettinadChicken","chettinad.jpg", "220", "tamilnadu"},
        {"FilterCoffee",    "coffee.jpg",    "30",  "tamilnadu"},
        {"MalabarParotta",  "parotta.jpg",   "50",  "tamilnadu"},
        {"KothuParotta",    "kothu.jpg",     "120", "tamilnadu"},
        {"EggFriedRice",    "egg_fr.jpg",    "150", "chinese"},
        {"ChickenFriedRice","chk_fr.jpg",    "180", "chinese"},
        {"EggNoodles",      "egg_nd.jpg",    "150", "chinese"},
        {"ChickenNoodles",  "chk_nd.jpg",    "180", "chinese"},
        {"SouthIndianMeals","meals.jpg",     "180", "sangeetha"},
        {"SambarRice",      "s_rice.jpg",    "90",  "sangeetha"},
        {"CurdRice",        "c_rice.jpg",    "70",  "sangeetha"},
        {"ChickenBiryani",  "burger.jpg",    "200", "sangeetha"},
        {"Chicken65",       "friedrice.jpg", "160", "sangeetha"}
    };

    switch (hotel) {
        case "sushi":   hotelName = "🍣 Tokyo Sushi";         break;
        case "gourmet": hotelName = "🍝 The Gourmet Kitchen"; break;
        case "steak":   hotelName = "🥩 Steakhouse Prime";    break;
        case "mexican": hotelName = "🌮 Mexican Grill";       break;
        case "tamilnadu": hotelName = "🍌 Dakshin Delight";      break;
        case "sangeetha": hotelName = "🍲 Sangeetha Bhavan";     break;
        case "chinese":   hotelName = "🥢 Dragon Wok";           break;
        default:        hotelName = "🍔 All Restaurants";     break;
    }

    // Build filtered items list
    java.util.List<String[]> filteredList = new java.util.ArrayList<>();
    for (String[] row : allItems) {
        if (row[3].equals(hotel) || hotel.equals("all")) {
            filteredList.add(new String[]{row[0], row[1], row[2]});
        }
    }
    String[][] items = filteredList.toArray(new String[0][]);

    // Cart & Total
    HashMap<String,Integer> cart =
        (HashMap<String,Integer>) session.getAttribute("cart");
    if(cart == null){ cart = new HashMap<>(); }

    HashMap<String,Integer> prices = new HashMap<>();
    prices.put("VegPizza",199); prices.put("Burger",129); prices.put("Pasta",149);
    prices.put("FriedRice",169); prices.put("Sandwich",99); prices.put("Noodles",139);
    prices.put("Sushi",249); prices.put("Tacos",179); prices.put("Salad",119); prices.put("Steak",399);

    prices.put("MasalaDosa",80); prices.put("IdliSambar",50); prices.put("MeduVada",40);
    prices.put("VenPongal",70); prices.put("ChettinadChicken",220); prices.put("FilterCoffee",30);
    prices.put("MalabarParotta",50); prices.put("KothuParotta",120);
    prices.put("EggFriedRice",150); prices.put("ChickenFriedRice",180);
    prices.put("EggNoodles",150); prices.put("ChickenNoodles",180);
    prices.put("SouthIndianMeals",180); prices.put("SambarRice",90); prices.put("CurdRice",70);
    prices.put("ChickenBiryani",200); prices.put("Chicken65",160);

    int initialTotal = 0;
    for (String[] item : items) {
        int qty = cart.getOrDefault(item[0], 0);
        initialTotal += qty * Integer.parseInt(item[2]);
    }

    // ── Fetch avg ratings per item from DB ─────────────────────
    java.util.HashMap<String,Double> avgRatings   = new java.util.HashMap<>();
    java.util.HashMap<String,Integer> reviewCounts = new java.util.HashMap<>();
    try {
        java.sql.Connection _rcon = com.foodapp.DBConnection.getConnection();
        java.sql.Statement _rst  = _rcon.createStatement();
        java.sql.ResultSet _rrs  = _rst.executeQuery(
            "SELECT item_name, ROUND(AVG(rating),1) AS avg, COUNT(*) AS cnt FROM reviews GROUP BY item_name"
        );
        while (_rrs.next()) {
            avgRatings.put(_rrs.getString("item_name"), _rrs.getDouble("avg"));
            reviewCounts.put(_rrs.getString("item_name"), _rrs.getInt("cnt"));
        }
        _rrs.close(); _rst.close(); _rcon.close();
    } catch(Exception _re) { /* DB may not have table yet — silently skip */ }
    // ── Save last visited hotel in session ──
    session.setAttribute("lastHotel", hotel);
%>

<div class="navbar">
    <span style="font-size: 22px; margin-right: 5px;">🍔</span>
    <span style="background: linear-gradient(135deg,#FF416C,#FF4B2B); -webkit-background-clip:text; -webkit-text-fill-color:transparent; background-clip:text; font-weight: 800;">FoodApp</span>
    
    <div style="flex: 1; display: flex; justify-content: flex-end; align-items: center; gap: 20px;">
        <a href="ProfileServlet" style="color: rgba(255,255,255,0.7); text-decoration: none; font-size: 14px; font-weight: 600; display: flex; align-items: center; gap: 6px;">
            <span>👤</span> Profile
        </a>
        <a href="OrderHistoryServlet" style="color: rgba(255,255,255,0.7); text-decoration: none; font-size: 14px; font-weight: 600; display: flex; align-items: center; gap: 6px;">
            <span>📜</span> My Orders
        </a>
        <a href="hotels.jsp" class="back-link" style="margin:0;">← Restaurants</a>
        <a href="cart.jsp" class="cart-link" id="cartNavLink" style="margin:0;">
            🛒 <span class="cart-badge" id="cartBadge" data-count="<%= _cartCount %>"><%= _cartCount > 0 ? _cartCount : "" %></span>
        </a>
    </div>
</div>

<div class="hotel-title"><%= hotelName %></div>

<!-- ── Search & Filter Bar ── -->
<div class="search-filter-bar">

    <!-- Search input -->
    <div class="search-wrapper">
        <span class="search-icon">🔍</span>
        <input type="text" id="searchInput" placeholder="Search food items..." oninput="applyFilters()" autocomplete="off">
    </div>

    <!-- Sort dropdown -->
    <select id="sortSelect" onchange="applyFilters()">
        <option value="default">Sort: Default</option>
        <option value="price-asc">Price: Low → High</option>
        <option value="price-desc">Price: High → Low</option>
        <option value="name-asc">Name: A → Z</option>
        <option value="name-desc">Name: Z → A</option>
    </select>

    <!-- Price range filter -->
    <div class="price-filter-group">
        <div class="price-filter-label">Max Price: <span id="priceRangeVal">₹500</span></div>
        <input type="range" id="priceRange" min="50" max="500" step="10" value="500" oninput="onPriceChange(this.value)">
    </div>

</div>
<div id="resultsCount"></div>

<div style="text-align:center;">
<div class="total">
Total Amount: ₹<span id="totalAmount"><%= initialTotal %></span>
</div>
</div>

<div class="container">

<%
for(int i=0;i<items.length;i++){
String name = items[i][0];
String image = items[i][1];
String price = items[i][2];
%>

<div class="card" data-name="<%= name.toLowerCase() %>" data-price="<%= price %>" data-index="<%= i %>">
<img src="<%= request.getContextPath() %>/images/<%= image %>" alt="<%= name %>">
<h3><%= name %></h3>
<p class="price">₹<%= price %></p>

<%
    double itemAvg  = avgRatings.getOrDefault(name, 0.0);
    int    itemCnt  = reviewCounts.getOrDefault(name, 0);
    String starsStr = "";
    if (itemCnt > 0) {
        int fullS = (int) Math.round(itemAvg);
        for (int s = 1; s <= 5; s++) starsStr += (s <= fullS ? "★" : "☆");
    }
%>
<div class="card-rating">
<% if (itemCnt > 0) { %>
    <span class="stars"><%= starsStr %></span>
    <span class="count">(<%= String.format("%.1f", itemAvg) %> · <%= itemCnt %> review<%= itemCnt != 1 ? "s" : "" %>)</span>
<% } else { %>
    <span class="stars empty">☆☆☆☆☆</span>
    <span class="count">(No reviews)</span>
<% } %>
</div>

<input type="hidden" id="itemName<%=i%>" value="<%=name%>">

<div class="qty" style="display: flex; flex-direction: column; align-items: center;">
<div style="margin-bottom: 5px;">
    <button onclick="changeLocalQty('<%=i%>', -1)">-</button>
    <span id="localQty<%=i%>">0</span>
    <button onclick="changeLocalQty('<%=i%>', 1)">+</button>
</div>
</div>

<button class="add-to-cart-btn" style="margin-top:8px;" onclick="addSingleToCart('<%=i%>')">🛒 Add to Cart</button>
<button class="place-order-btn" onclick="placeSingleOrder('<%=i%>')">⚡ Place Order</button>

<a href="reviews.jsp?item=<%= java.net.URLEncoder.encode(name, "UTF-8") %>&hotel=<%= hotel %>" class="review-btn" style="margin-top:8px;">⭐ Ratings & Reviews</a>

<!-- Wishlist Heart Button -->
<button class="wishlist-btn" data-item="<%= name %>"
        onclick="toggleWishlist('<%= name %>', this)"
        style="width:100%; margin-top:8px; padding:8px 12px; background:transparent;
               border:1.5px solid rgba(255,255,255,0.15); border-radius:10px;
               font-size:14px; font-weight:700; cursor:pointer; font-family:'Outfit',sans-serif;
               color:rgba(255,255,255,0.5); transition:all 0.2s; display:flex; align-items:center;
               justify-content:center; gap:6px;">♡ Wishlist</button>

</div>

<%
}
%>

    <!-- No results placeholder -->
    <div id="noResults">
        <span>🍽️</span>
        No items match your search.
    </div>

</div>

<div class="global-actions">
    <button class="add-to-cart-btn" onclick="addAllToCart()">🛒 Add Selected to Cart</button>
    <button class="place-order-btn" onclick="placeAllOrder()">⚡ Place Order Now</button>
</div>
<div id="globalMsg" style="display:none;color:#2ed573;font-size:16px;margin-top:6px;font-weight:bold;text-align:center;">All selected items added to cart!</div>

<script>
// ── Search & Filter Logic ─────────────────────────────────────────
var allCards = [];

window.addEventListener('DOMContentLoaded', function() {
    // Snapshot all cards on load
    allCards = Array.from(document.querySelectorAll('.card'));
    updateResultsCount(allCards.length, allCards.length);
    // Load wishlist state
    loadWishlist();
});

// ── Wishlist Management ─────────────────────────────────────
function loadWishlist() {
    var xhr = new XMLHttpRequest();
    xhr.open('GET', 'WishlistServlet', true);
    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4 && xhr.status === 200) {
            try {
                var list = JSON.parse(xhr.responseText) || [];
                list.forEach(function(item) { updateWishlistBtn(item, true); });
            } catch(e) {}
        }
    };
    xhr.send();
}

function updateWishlistBtn(itemName, wishlisted) {
    var btns = document.querySelectorAll('.wishlist-btn[data-item="' + itemName + '"]');
    btns.forEach(function(btn) {
        if (wishlisted) {
            btn.innerHTML = '\u2764\ufe0f Wishlisted';
            btn.style.background = 'rgba(255,65,108,0.12)';
            btn.style.borderColor = '#FF4757';
            btn.style.color = '#FF4757';
        } else {
            btn.innerHTML = '\u2661 Wishlist';
            btn.style.background = 'transparent';
            btn.style.borderColor = 'rgba(255,255,255,0.15)';
            btn.style.color = 'rgba(255,255,255,0.5)';
        }
    });
}

function toggleWishlist(itemName, btn) {
    var xhr = new XMLHttpRequest();
    xhr.open('POST', 'WishlistServlet', true);
    xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4 && xhr.status === 200) {
            try {
                var res = JSON.parse(xhr.responseText);
                if (res.wishlisted !== undefined) {
                    updateWishlistBtn(itemName, res.wishlisted);
                    btn.style.transform = 'scale(1.1)';
                    setTimeout(function() { btn.style.transform = 'scale(1)'; }, 200);
                }
            } catch(e) {}
        }
    };
    xhr.send('action=toggle&item=' + encodeURIComponent(itemName));
}

function onPriceChange(val) {
    document.getElementById('priceRangeVal').textContent = '₹' + val;
    applyFilters();
}

function applyFilters() {
    var query   = document.getElementById('searchInput').value.trim().toLowerCase();
    var maxPrice = parseInt(document.getElementById('priceRange').value);
    var sort    = document.getElementById('sortSelect').value;
    var container = document.querySelector('.container');
    var noResults = document.getElementById('noResults');

    // 1. Filter
    var visible = [];
    var hidden  = [];
    allCards.forEach(function(card) {
        var name  = card.getAttribute('data-name')  || '';
        var price = parseInt(card.getAttribute('data-price') || '0');
        var matchSearch = (query === '' || name.indexOf(query) !== -1);
        var matchPrice  = (price <= maxPrice);
        if (matchSearch && matchPrice) {
            visible.push(card);
        } else {
            hidden.push(card);
        }
    });

    // 2. Sort visible cards
    visible.sort(function(a, b) {
        var pa = parseInt(a.getAttribute('data-price'));
        var pb = parseInt(b.getAttribute('data-price'));
        var na = a.getAttribute('data-name');
        var nb = b.getAttribute('data-name');
        if (sort === 'price-asc')  return pa - pb;
        if (sort === 'price-desc') return pb - pa;
        if (sort === 'name-asc')   return na.localeCompare(nb);
        if (sort === 'name-desc')  return nb.localeCompare(na);
        return parseInt(a.getAttribute('data-index')) - parseInt(b.getAttribute('data-index'));
    });

    // 3. Hide filtered-out cards
    hidden.forEach(function(card) { card.classList.add('hidden'); });

    // 4. Show and re-order visible cards
    visible.forEach(function(card) {
        card.classList.remove('hidden');
        container.appendChild(card); // move to end in sorted order
    });

    // 5. No-results state
    if (visible.length === 0) {
        noResults.style.display = 'block';
    } else {
        noResults.style.display = 'none';
    }

    updateResultsCount(visible.length, allCards.length);
}

function updateResultsCount(visible, total) {
    var el = document.getElementById('resultsCount');
    if (!el) return;
    if (visible === total) {
        el.textContent = 'Showing all ' + total + ' items';
    } else {
        el.textContent = 'Showing ' + visible + ' of ' + total + ' items';
    }
}

// ── Quantity Controls ─────────────────────────────────────────────
function changeLocalQty(index, delta) {
    var span = document.getElementById("localQty" + index);
    var qty = parseInt(span.innerText);
    qty += delta;
    if (qty < 0) qty = 0;
    span.innerText = qty;
}

// ── Helper: collect selected items ──────────────────────────────────
function collectSelected() {
    var result = [];
    var itemCount = <%= items.length %>;
    for (var i = 0; i < itemCount; i++) {
        var qty = parseInt(document.getElementById("localQty" + i).innerText);
        if (qty > 0) {
            result.push({ name: document.getElementById("itemName" + i).value, qty: qty, idx: i });
        }
    }
    return result;
}

// ── Add single item to cart (per-card button) ─────────────────────────
function addSingleToCart(index) {
    var qty = parseInt(document.getElementById("localQty" + index).innerText);
    if (qty <= 0) { alert("Please select a quantity first!"); return; }
    var itemName = document.getElementById("itemName" + index).value;
    var dataStr = "action=bulkAdd&" + encodeURIComponent(itemName) + "=" + qty;

    var xhr = new XMLHttpRequest();
    xhr.open("POST", "CartServlet", true);
    xhr.setRequestHeader("Content-Type", "application/x-www-form-urlencoded");
    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4 && xhr.status === 200) {
            var data = xhr.responseText.trim().split(",");
            if (data.length > 1) document.getElementById("totalAmount").innerText = data[1];
            updateCartBadge();
            document.getElementById("localQty" + index).innerText = "0";
            showToast("\u2705 " + itemName + " added to cart!", "#2ed573");
        }
    };
    xhr.send(dataStr);
}

// ── Place Order for single item (per-card button) ─────────────────────
function placeSingleOrder(index) {
    var qty = parseInt(document.getElementById("localQty" + index).innerText);
    if (qty <= 0) { alert("Please select a quantity first!"); return; }
    var itemName = document.getElementById("itemName" + index).value;
    var dataStr = "action=directOrder&" + encodeURIComponent(itemName) + "=" + qty;

    var xhr = new XMLHttpRequest();
    xhr.open("POST", "CartServlet", true);
    xhr.setRequestHeader("Content-Type", "application/x-www-form-urlencoded");
    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4 && xhr.status === 200) {
            var res = xhr.responseText.trim();
            if (res === "ok") {
                window.location.href = "checkout.jsp";
            } else {
                alert("Something went wrong. Please try again.");
            }
        }
    };
    xhr.send(dataStr);
}

// ── Add ALL selected to cart ──────────────────────────────────────────
function addAllToCart() {
    var selected = collectSelected();
    if (selected.length === 0) { alert("Please select at least one item quantity to add!"); return; }

    var dataStr = "action=bulkAdd";
    selected.forEach(function(s) { dataStr += "&" + encodeURIComponent(s.name) + "=" + s.qty; });

    var xhr = new XMLHttpRequest();
    xhr.open("POST", "CartServlet", true);
    xhr.setRequestHeader("Content-Type", "application/x-www-form-urlencoded");
    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4 && xhr.status === 200) {
            var data = xhr.responseText.trim().split(",");
            if (data.length > 1) document.getElementById("totalAmount").innerText = data[1];
            updateCartBadge();
            var msg = document.getElementById("globalMsg");
            msg.style.display = "block";
            setTimeout(function() { msg.style.display = "none"; }, 3000);
            selected.forEach(function(s) { document.getElementById("localQty" + s.idx).innerText = "0"; });
        }
    };
    xhr.send(dataStr);
}

// ── Place Order for ALL selected (skip cart) ──────────────────────────
function placeAllOrder() {
    var selected = collectSelected();
    if (selected.length === 0) { alert("Please select at least one item quantity!"); return; }

    var dataStr = "action=directOrder";
    selected.forEach(function(s) { dataStr += "&" + encodeURIComponent(s.name) + "=" + s.qty; });

    var xhr = new XMLHttpRequest();
    xhr.open("POST", "CartServlet", true);
    xhr.setRequestHeader("Content-Type", "application/x-www-form-urlencoded");
    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4 && xhr.status === 200) {
            var res = xhr.responseText.trim();
            if (res === "ok") {
                window.location.href = "checkout.jsp";
            } else {
                alert("Something went wrong. Please try again.");
            }
        }
    };
    xhr.send(dataStr);
}

// ── Toast Notification ──────────────────────────────────────────────
function showToast(msg, color) {
    var t = document.getElementById('toast-notif');
    if (!t) {
        t = document.createElement('div');
        t.id = 'toast-notif';
        t.style.cssText = 'position:fixed;bottom:30px;left:50%;transform:translateX(-50%) translateY(20px);' +
            'background:#1e1e2e;border:1px solid rgba(255,255,255,0.15);color:#fff;padding:14px 24px;' +
            'border-radius:14px;font-weight:700;font-size:15px;z-index:9999;opacity:0;' +
            'transition:all 0.35s cubic-bezier(0.34,1.56,0.64,1);box-shadow:0 8px 30px rgba(0,0,0,0.5);';
        document.body.appendChild(t);
    }
    t.textContent = msg;
    t.style.borderColor = color || 'rgba(255,255,255,0.15)';
    t.style.opacity = '1';
    t.style.transform = 'translateX(-50%) translateY(0)';
    clearTimeout(t._timer);
    t._timer = setTimeout(function() {
        t.style.opacity = '0';
        t.style.transform = 'translateX(-50%) translateY(20px)';
    }, 2800);
}

// ── Cart Badge Live Update ──────────────────────────────────────
function updateCartBadge() {
    var xhr2 = new XMLHttpRequest();
    xhr2.open('GET', 'CartBadgeServlet', true);
    xhr2.onreadystatechange = function() {
        if (xhr2.readyState === 4 && xhr2.status === 200) {
            var count = parseInt(xhr2.responseText.trim()) || 0;
            var badge = document.getElementById('cartBadge');
            badge.setAttribute('data-count', count);
            badge.textContent = count > 0 ? count : '';
            // Pop animation
            badge.classList.add('bump');
            setTimeout(function() { badge.classList.remove('bump'); }, 300);
        }
    };
    xhr2.send();
}
</script>
</body>
</html>