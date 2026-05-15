<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%
    // --- Session Guard: must be logged in ---
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String userEmail = (String) session.getAttribute("user");
%>
<%
    // Cart badge count
    HashMap<String,Integer> _hCart = (HashMap<String,Integer>) session.getAttribute("cart");
    int _hCartCount = 0;
    if (_hCart != null) { for (int _q : _hCart.values()) { if (_q > 0) _hCartCount += _q; } }

    // Last visited restaurant (for recommendations)
    String lastHotel = (String) session.getAttribute("lastHotel");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>FoodApp — Select Restaurant</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Choose from our curated selection of restaurants and cuisine styles on FoodApp.">
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        body {
            font-family: 'Outfit', sans-serif;
            background: linear-gradient(180deg, #091a26 0%, #0f1014 100%);
            background-attachment: fixed;
            min-height: 100vh;
        }

        /* ── Navbar ── */
        .navbar {
            background: rgba(10, 15, 25, 0.85);
            backdrop-filter: blur(15px);
            position: sticky; top: 0; z-index: 1000;
            border-bottom: 1px solid rgba(255,255,255,0.1);
            box-shadow: 0 4px 30px rgba(0,0,0,0.5);
            color: #fff;
            padding: 15px 30px;
            display: flex; justify-content: space-between; align-items: center;
        }
        .brand { background: linear-gradient(135deg,#FF416C,#FF4B2B); -webkit-background-clip:text; -webkit-text-fill-color:transparent; background-clip:text; font-weight:800; font-size:22px; }
        .nav-right { display:flex; align-items:center; gap:20px; }
        .nav-right a { color:rgba(255,255,255,0.65); text-decoration:none; font-size:14px; font-weight:600; transition:color 0.2s; }
        .nav-right a:hover { color:#FF4757; }

        /* ── Cart Badge ── */
        .cart-link { position:relative; color:white; text-decoration:none; font-size:22px; line-height:1; }
        .cart-badge {
            position:absolute; top:-8px; right:-10px;
            background:linear-gradient(135deg,#FF416C,#FF4B2B);
            color:#fff; font-size:10px; font-weight:800;
            min-width:18px; height:18px; border-radius:10px;
            display:flex; align-items:center; justify-content:center;
            padding:0 4px; pointer-events:none;
        }
        .cart-badge[data-count="0"] { display:none; }

        /* ── Hero Section ── */
        .hero {
            text-align:center;
            padding: 50px 20px 28px;
            animation: slideUp 0.5s ease;
        }
        .hero-title {
            font-size: clamp(26px, 5vw, 40px);
            font-weight: 800; color:#fff;
            margin-bottom: 10px;
        }
        .hero-title span {
            background: linear-gradient(135deg,#FF416C,#FF4B2B);
            -webkit-background-clip:text; -webkit-text-fill-color:transparent; background-clip:text;
        }
        .hero-sub { color:rgba(255,255,255,0.45); font-size:15px; font-weight:500; }

        /* ── Recommended Banner ── */
        .recommended-banner {
            max-width: 1200px; margin: 0 auto 10px; padding: 0 20px;
        }
        .rec-label {
            display:inline-flex; align-items:center; gap:8px;
            background:rgba(255,165,2,0.1); border:1px solid rgba(255,165,2,0.25);
            border-radius:20px; padding:6px 16px;
            font-size:13px; font-weight:700; color:#ffa502;
            margin-bottom:12px; animation:slideUp 0.6s ease;
        }

        /* ── Container ── */
        .container {
            display:flex; flex-wrap:wrap; justify-content:center;
            max-width:1250px; margin:0 auto; padding:10px 16px 60px;
            gap:24px;
        }

        /* ── Hotel Card ── */
        .hotel-card {
            width: 310px;
            background: #fff;
            border-radius: 22px;
            overflow: hidden;
            box-shadow: 0 10px 35px rgba(0,0,0,0.4);
            text-decoration: none;
            display: flex; flex-direction: column;
            transition: transform 0.35s cubic-bezier(0.25,0.8,0.25,1), box-shadow 0.35s;
            animation: slideUp 0.6s ease both;
            position: relative;
        }
        .hotel-card:hover {
            transform: translateY(-12px);
            box-shadow: 0 20px 50px rgba(0,0,0,0.6), 0 0 0 2px #FF4757;
        }
        .hotel-card.recommended {
            box-shadow: 0 10px 35px rgba(255,165,2,0.3), 0 0 0 2px #ffa502;
        }
        .hotel-card.recommended:hover {
            box-shadow: 0 20px 50px rgba(255,165,2,0.5), 0 0 0 2px #ffa502;
        }

        /* Card image */
        .hotel-img-wrap { position:relative; overflow:hidden; }
        .hotel-img-wrap img {
            width:100%; height:200px; object-fit:cover;
            display:block;
            transition: transform 0.4s ease;
        }
        .hotel-card:hover .hotel-img-wrap img { transform: scale(1.06); }

        /* Open badge */
        .open-badge {
            position:absolute; top:12px; left:12px;
            background:rgba(46,213,115,0.9);
            color:#fff; font-size:10px; font-weight:800;
            padding:4px 10px; border-radius:20px;
            text-transform:uppercase; letter-spacing:0.5px;
            backdrop-filter: blur(4px);
        }

        /* Recommended badge */
        .rec-badge {
            position:absolute; top:12px; right:12px;
            background:rgba(255,165,2,0.9);
            color:#fff; font-size:10px; font-weight:800;
            padding:4px 10px; border-radius:20px;
            backdrop-filter: blur(4px);
        }

        /* Card body */
        .hotel-body { padding:18px 20px 20px; flex:1; display:flex; flex-direction:column; }

        .hotel-name { font-size:20px; font-weight:800; color:#111; margin-bottom:4px; }
        .hotel-desc { color:#8e909a; font-weight:500; font-size:14px; margin-bottom:12px; }

        /* Cuisine tags */
        .cuisine-tags { display:flex; flex-wrap:wrap; gap:6px; margin-bottom:14px; }
        .tag {
            font-size:11px; font-weight:700; padding:3px 10px; border-radius:20px;
            text-transform:uppercase; letter-spacing:0.4px;
        }
        .tag-spicy  { background:rgba(255,71,87,0.1);  color:#FF4757; border:1px solid rgba(255,71,87,0.25); }
        .tag-veg    { background:rgba(46,213,115,0.1); color:#2ed573; border:1px solid rgba(46,213,115,0.25); }
        .tag-nonveg { background:rgba(255,165,2,0.1);  color:#ffa502; border:1px solid rgba(255,165,2,0.25); }
        .tag-premium{ background:rgba(168,85,247,0.1); color:#c084fc; border:1px solid rgba(168,85,247,0.25); }
        .tag-chinese{ background:rgba(59,130,246,0.1); color:#60a5fa; border:1px solid rgba(59,130,246,0.25); }
        .tag-south  { background:rgba(251,191,36,0.1); color:#f59e0b; border:1px solid rgba(251,191,36,0.25); }

        /* Rating row */
        .hotel-rating {
            display:flex; align-items:center; justify-content:space-between;
            margin-top:auto; padding-top:12px;
            border-top:1px solid #f0f0f0;
        }
        .stars { color:#FFD700; font-size:14px; letter-spacing:1px; }
        .rating-num { font-size:13px; font-weight:700; color:#555; }
        .order-count { font-size:12px; color:#aaa; font-weight:500; }

        /* ── Animations ── */
        @keyframes slideUp { from { opacity:0; transform:translateY(28px); } to { opacity:1; transform:translateY(0); } }

        /* ── Responsive ── */
        @media (max-width:700px) {
            .hotel-card { width:calc(100% - 0px); max-width:360px; }
            .hero-title { font-size:24px; }
        }
    </style>
</head>
<body>

<div class="navbar">
    <span>🍔 <span class="brand">FoodApp</span></span>
    <div class="nav-right">
        <a href="ProfileServlet">👤 Profile</a>
        <a href="OrderHistoryServlet">📜 My Orders</a>
        <a href="LogoutServlet" style="color:rgba(255,255,255,0.35);">Logout</a>
        <a href="cart.jsp" class="cart-link" style="margin:0;">
            🛒 <span class="cart-badge" data-count="<%= _hCartCount %>"><%= _hCartCount > 0 ? _hCartCount : "" %></span>
        </a>
    </div>
</div>

<!-- ── Hero ── -->
<div class="hero">
    <h1 class="hero-title">Choose Your <span>Restaurant</span></h1>
    <p class="hero-sub">Fresh, delicious food delivered to your door</p>
</div>

<%
    // Restaurant data: {key, name, img, desc, tags, stars, reviews, isRec}
    String[][] restaurants = {
        {"gourmet",   "The Gourmet Kitchen",  "hotel_gourmet.jpg",  "Italian & Urban Fusion",          "premium,veg,nonveg", "4.8", "2.1k"},
        {"tamilnadu", "Dakshin Delight",       "hotel_tn.jpg",       "Authentic Tamil Breakfast",        "south,veg,spicy",    "4.7", "1.8k"},
        {"sangeetha", "Sangeetha Bhavan",      "meals.jpg",          "Traditional Tamil Meals & Biryani","south,veg,nonveg",   "4.6", "3.2k"},
        {"sushi",     "Tokyo Sushi",           "hotel_sushi.jpg",    "Premium Japanese & Sushi",         "premium,nonveg",     "4.9", "980"},
        {"chinese",   "Dragon Wok",            "hotel_chinese.jpg",  "Chinese Fried Rice & Noodles",     "chinese,spicy,nonveg","4.5","1.4k"},
        {"mexican",   "Mexican Grill",         "hotel_mexican.jpg",  "Authentic Tacos & Spices",         "spicy,nonveg",       "4.6", "1.1k"},
        {"steak",     "Steakhouse Prime",      "hotel_steak.jpg",    "Luxury Chops & Salads",            "premium,nonveg",     "4.7", "760"},
    };

    java.util.Map<String,String> tagClasses = new java.util.HashMap<>();
    tagClasses.put("premium","tag-premium"); tagClasses.put("veg","tag-veg");
    tagClasses.put("nonveg","tag-nonveg");   tagClasses.put("spicy","tag-spicy");
    tagClasses.put("chinese","tag-chinese"); tagClasses.put("south","tag-south");

    java.util.Map<String,String> tagLabels = new java.util.HashMap<>();
    tagLabels.put("premium","★ Premium"); tagLabels.put("veg","🥦 Veg");
    tagLabels.put("nonveg","🍗 Non-Veg"); tagLabels.put("spicy","🌶 Spicy");
    tagLabels.put("chinese","🥢 Chinese"); tagLabels.put("south","🍛 South Indian");
%>

<!-- ── Recommended Banner ── -->
<% if (lastHotel != null) { %>
<div class="recommended-banner">
    <div class="rec-label">⚡ Based on your last order — we recommend visiting again</div>
</div>
<% } %>

<!-- ── Cards Grid ── -->
<div class="container">
<% for (int ri = 0; ri < restaurants.length; ri++) {
    String[] r = restaurants[ri];
    String rKey = r[0]; String rName = r[1]; String rImg = r[2];
    String rDesc = r[3]; String rTagsStr = r[4];
    String rStars = r[5]; String rReviews = r[6];
    boolean isRec = rKey.equals(lastHotel);
    String[] tags = rTagsStr.split(",");
    // Generate star display
    double starsVal = Double.parseDouble(rStars);
    int fullS = (int)starsVal;
    StringBuilder starStr = new StringBuilder();
    for (int s=1;s<=5;s++) starStr.append(s<=fullS ? "★" : "☆");
%>
    <a href="home.jsp?hotel=<%= rKey %>" class="hotel-card <%= isRec ? "recommended" : "" %>"
       style="animation-delay:<%= ri * 80 %>ms">
        <div class="hotel-img-wrap">
            <img src="images/<%= rImg %>" alt="<%= rName %>">
            <span class="open-badge">🟢 Open Now</span>
            <% if (isRec) { %><span class="rec-badge">⚡ Recommended</span><% } %>
        </div>
        <div class="hotel-body">
            <div class="hotel-name"><%= rName %></div>
            <div class="hotel-desc"><%= rDesc %></div>
            <div class="cuisine-tags">
                <% for (String tag : tags) {
                    String tc = tagClasses.getOrDefault(tag.trim(), "tag-veg");
                    String tl = tagLabels.getOrDefault(tag.trim(), tag); %>
                <span class="tag <%= tc %>"><%= tl %></span>
                <% } %>
            </div>
            <div class="hotel-rating">
                <div>
                    <div class="stars"><%= starStr %></div>
                    <div class="rating-num"><%= rStars %> · <%= rReviews %> reviews</div>
                </div>
                <div class="order-count">25–40 min</div>
            </div>
        </div>
    </a>
<% } %>
</div>

<script>
// Save last visited hotel to session via a tiny ping
// (No server-side needed for last hotel — we track it on home.jsp visit)
</script>

</body>
</html>
