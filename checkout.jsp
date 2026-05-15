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

    Map<String, String> images = new HashMap<>();
    images.put("VegPizza","pizza.jpg");    images.put("Burger","burger.jpg");
    images.put("Pasta","pasta.jpg");       images.put("FriedRice","friedrice.jpg");
    images.put("Sandwich","sandwich.jpg"); images.put("Noodles","noodles.jpg");
    images.put("Sushi","sushi.jpg");       images.put("Tacos","tacos.jpg");
    images.put("Salad","salad.jpg");       images.put("Steak","steak.jpg");
    images.put("MasalaDosa","dosa.jpg");   images.put("IdliSambar","idli.jpg");
    images.put("MeduVada","vada.jpg");     images.put("VenPongal","pongal.jpg");
    images.put("ChettinadChicken","chettinad.jpg"); images.put("FilterCoffee","coffee.jpg");
    images.put("MalabarParotta","parotta.jpg"); images.put("KothuParotta","kothu.jpg");
    images.put("EggFriedRice","egg_fr.jpg");    images.put("ChickenFriedRice","chk_fr.jpg");
    images.put("EggNoodles","egg_nd.jpg");      images.put("ChickenNoodles","chk_nd.jpg");
    images.put("SouthIndianMeals","meals.jpg"); images.put("SambarRice","s_rice.jpg");
    images.put("CurdRice","c_rice.jpg");        images.put("ChickenBiryani","burger.jpg");
    images.put("Chicken65","friedrice.jpg");

    int subtotal = 0;
    int itemCount = 0;
    if (cart != null) {
        for (Map.Entry<String, Integer> e : cart.entrySet()) {
            if (e.getValue() > 0) {
                subtotal  += prices.getOrDefault(e.getKey(), 0) * e.getValue();
                itemCount += e.getValue();
            }
        }
    }

    if (subtotal == 0) {
        response.sendRedirect("cart.jsp");
        return;
    }

    int deliveryFee = (subtotal < 300) ? 40 : 0;
    int grandTotal  = subtotal + deliveryFee;
    String userEmail = (String) session.getAttribute("user");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Checkout — FoodApp</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        body {
            font-family: 'Outfit', sans-serif;
            background: linear-gradient(180deg, #0b1120 0%, #070a10 100%);
            min-height: 100vh;
            color: #e8eaf0;
        }

        /* ── Navbar ── */
        .navbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 15px 30px;
            background: rgba(11, 17, 32, 0.85);
            backdrop-filter: blur(15px);
            border-bottom: 1px solid rgba(255,255,255,0.08);
            font-size: 22px;
            font-weight: 800;
            position: sticky;
            top: 0;
            z-index: 1000;
        }
        .navbar a { color: rgba(255,255,255,0.5); text-decoration: none; font-size: 14px; font-weight: 600; transition: color 0.2s; }
        .navbar a:hover { color: #FF4757; }
        .brand { background: linear-gradient(135deg,#FF416C,#FF4B2B); -webkit-background-clip:text; -webkit-text-fill-color:transparent; background-clip:text; }

        /* ── Progress Steps ── */
        .progress-bar {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 0;
            padding: 24px 20px 10px;
        }
        .step {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 13px;
            font-weight: 600;
        }
        .step-num {
            width: 28px; height: 28px;
            border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            font-size: 12px; font-weight: 800;
        }
        .step.done .step-num   { background: linear-gradient(135deg,#FF416C,#FF4B2B); color: #fff; }
        .step.active .step-num { background: linear-gradient(135deg,#FF416C,#FF4B2B); color: #fff; box-shadow: 0 0 0 3px rgba(255,65,108,0.25); }
        .step.pending .step-num { background: rgba(255,255,255,0.1); color: rgba(255,255,255,0.4); }
        .step.done .step-label   { color: rgba(255,255,255,0.65); }
        .step.active .step-label { color: #fff; font-weight: 700; }
        .step.pending .step-label { color: rgba(255,255,255,0.3); }
        .step-line {
            flex: 0 0 50px;
            height: 2px;
            background: rgba(255,255,255,0.1);
            margin: 0 8px;
        }
        .step-line.done { background: linear-gradient(90deg,#FF416C,#FF4B2B); }

        /* ── Page Layout ── */
        .page-wrap {
            max-width: 1100px;
            margin: 24px auto;
            padding: 0 20px 80px;
            display: grid;
            grid-template-columns: 1fr 340px;
            gap: 28px;
        }

        /* ── Card ── */
        .card {
            background: rgba(255,255,255,0.04);
            border: 1px solid rgba(255,255,255,0.09);
            border-radius: 22px;
            padding: 28px 30px;
            margin-bottom: 20px;
            animation: slideUp 0.5s ease;
        }
        .card-title {
            font-size: 17px;
            font-weight: 800;
            color: #fff;
            margin-bottom: 22px;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .card-title::after {
            content: '';
            flex: 1;
            height: 1px;
            background: rgba(255,255,255,0.07);
        }

        /* ── Form Fields ── */
        .form-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
        .form-full  { grid-column: 1 / -1; }

        .field { display: flex; flex-direction: column; gap: 6px; }
        .field label {
            font-size: 12px;
            font-weight: 700;
            color: rgba(255,255,255,0.5);
            text-transform: uppercase;
            letter-spacing: 0.6px;
        }
        .field input,
        .field select,
        .field textarea {
            padding: 13px 16px;
            border-radius: 12px;
            border: 1.5px solid rgba(255,255,255,0.12);
            background: rgba(255,255,255,0.06);
            color: #fff;
            font-size: 15px;
            font-family: 'Outfit', sans-serif;
            outline: none;
            transition: border-color 0.25s, background 0.25s, box-shadow 0.25s;
            width: 100%;
            margin: 0;
        }
        .field input::placeholder,
        .field textarea::placeholder { color: rgba(255,255,255,0.25); }
        .field input:focus,
        .field select:focus,
        .field textarea:focus {
            border-color: #FF4757;
            background: rgba(255,255,255,0.09);
            box-shadow: 0 0 0 3px rgba(255,71,87,0.15);
        }
        .field select option { background: #1a2035; }
        .field textarea { min-height: 80px; resize: vertical; }

        /* ── Payment Options ── */
        .payment-options { display: flex; flex-direction: column; gap: 10px; }
        .payment-option {
            display: flex;
            align-items: center;
            gap: 14px;
            padding: 14px 18px;
            border: 1.5px solid rgba(255,255,255,0.10);
            border-radius: 14px;
            cursor: pointer;
            transition: border-color 0.2s, background 0.2s;
        }
        .payment-option:hover { background: rgba(255,255,255,0.04); }
        .payment-option.selected {
            border-color: #FF4757;
            background: rgba(255,71,87,0.08);
        }
        .payment-option input[type="radio"] { display: none; }
        .radio-dot {
            width: 18px; height: 18px;
            border-radius: 50%;
            border: 2px solid rgba(255,255,255,0.3);
            flex-shrink: 0;
            display: flex; align-items: center; justify-content: center;
            transition: border-color 0.2s;
        }
        .payment-option.selected .radio-dot {
            border-color: #FF4757;
        }
        .radio-dot::after {
            content: '';
            width: 8px; height: 8px;
            border-radius: 50%;
            background: #FF4757;
            display: none;
        }
        .payment-option.selected .radio-dot::after { display: block; }
        .payment-icon { font-size: 22px; }
        .payment-label { font-size: 15px; font-weight: 700; color: #fff; }
        .payment-sub   { font-size: 12px; color: rgba(255,255,255,0.4); }

        /* ── Order Summary Sidebar ── */
        .summary-panel { position: sticky; top: 90px; height: fit-content; }
        .summary-card {
            background: rgba(255,255,255,0.04);
            border: 1px solid rgba(255,255,255,0.09);
            border-radius: 22px;
            padding: 24px;
            animation: slideUp 0.55s ease;
        }
        .summary-title {
            font-size: 16px; font-weight: 800; color: #fff;
            margin-bottom: 18px; padding-bottom: 14px;
            border-bottom: 1px solid rgba(255,255,255,0.08);
        }
        .order-item {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 10px;
            padding: 10px 0;
            border-bottom: 1px solid rgba(255,255,255,0.06);
        }
        .order-item:last-of-type { border-bottom: none; }
        .order-item-name  { font-size: 14px; font-weight: 600; color: rgba(255,255,255,0.8); }
        .order-item-qty   { font-size: 12px; color: rgba(255,255,255,0.35); }
        .order-item-price { font-size: 14px; font-weight: 700; color: #fff; white-space: nowrap; }

        .summary-divider { border: none; border-top: 1px dashed rgba(255,255,255,0.1); margin: 14px 0; }
        .summary-row {
            display: flex; justify-content: space-between;
            font-size: 13px; color: rgba(255,255,255,0.55);
            margin-bottom: 8px; font-weight: 500;
        }
        .summary-row strong { color: #fff; font-weight: 700; }
        .summary-grand {
            display: flex; justify-content: space-between;
            font-size: 20px; font-weight: 800; margin: 16px 0;
        }
        .summary-grand .amount {
            background: linear-gradient(135deg,#FF416C,#FF4B2B);
            -webkit-background-clip: text; -webkit-text-fill-color: transparent; background-clip: text;
        }
        .free-tag { background:rgba(46,213,115,0.15); color:#2ed573; border:1px solid rgba(46,213,115,0.25); padding:2px 9px; border-radius:20px; font-size:11px; font-weight:700; }
        .paid-tag { background:rgba(255,165,2,0.15);  color:#ffa502; border:1px solid rgba(255,165,2,0.25);  padding:2px 9px; border-radius:20px; font-size:11px; font-weight:700; }

        /* ── Place Order Button ── */
        .btn-order {
            display: block; width: 100%;
            padding: 16px;
            background: linear-gradient(135deg,#FF416C,#FF4B2B);
            color: #fff; border: none; border-radius: 14px;
            font-size: 17px; font-weight: 800;
            font-family: 'Outfit', sans-serif;
            cursor: pointer; text-align: center;
            transition: opacity 0.2s, transform 0.2s, box-shadow 0.2s;
            box-shadow: 0 8px 28px rgba(255,65,108,0.35);
            letter-spacing: 0.3px;
        }
        .btn-order:hover { opacity: 0.9; transform: translateY(-2px); box-shadow: 0 12px 35px rgba(255,65,108,0.5); }
        .btn-order:disabled { opacity: 0.5; cursor: not-allowed; transform: none; }

        /* Error message */
        .error-msg {
            display: none;
            margin-top: 12px;
            padding: 10px 14px;
            background: rgba(255,65,108,0.12);
            border: 1px solid rgba(255,65,108,0.3);
            border-radius: 10px;
            font-size: 13px;
            color: #FF4757;
            font-weight: 600;
        }

        /* Animations */
        @keyframes slideUp {
            from { opacity: 0; transform: translateY(22px); }
            to   { opacity: 1; transform: translateY(0); }
        }

        @media (max-width: 768px) {
            .page-wrap { grid-template-columns: 1fr; }
            .summary-panel { position: static; }
            .form-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>

<!-- Navbar -->
<nav class="navbar">
    <span>🍔 <span class="brand">FoodApp</span></span>
    <a href="cart.jsp">← Back to Cart</a>
</nav>

<!-- Progress Steps -->
<div class="progress-bar">
    <div class="step done">
        <div class="step-num">✓</div>
        <div class="step-label">Cart</div>
    </div>
    <div class="step-line done"></div>
    <div class="step active">
        <div class="step-num">2</div>
        <div class="step-label">Checkout</div>
    </div>
    <div class="step-line"></div>
    <div class="step pending">
        <div class="step-num">3</div>
        <div class="step-label">Confirmed</div>
    </div>
</div>

<form id="checkoutForm" action="OrderServlet" method="post" onsubmit="return validateForm()">
<input type="hidden" name="total"        value="<%= grandTotal %>">
<input type="hidden" name="subtotal"     value="<%= subtotal %>">
<input type="hidden" name="deliveryFee"  value="<%= deliveryFee %>">
<input type="hidden" name="paymentMode"  id="paymentModeInput" value="COD">

<div class="page-wrap">

    <!-- ── Left: Forms ── -->
    <div>

        <!-- Delivery Address -->
        <div class="card">
            <div class="card-title">📍 Delivery Address</div>
            <div class="form-grid">
                <div class="field">
                    <label>Full Name *</label>
                    <input type="text" name="fullName" id="fullName" placeholder="John Doe" required>
                </div>
                <div class="field">
                    <label>Phone Number *</label>
                    <input type="tel" name="phone" id="phone" placeholder="9876543210" maxlength="10" required>
                </div>
                <div class="field form-full">
                    <label>Street Address *</label>
                    <input type="text" name="address" id="address" placeholder="House No., Street Name, Area" required>
                </div>
                <div class="field">
                    <label>City *</label>
                    <input type="text" name="city" id="city" placeholder="Mumbai" required>
                </div>
                <div class="field">
                    <label>PIN Code *</label>
                    <input type="text" name="pincode" id="pincode" placeholder="400001" maxlength="6" required>
                </div>
                <div class="field">
                    <label>State</label>
                    <select name="state">
                        <option value="">Select State</option>
                        <option>Maharashtra</option>
                        <option>Delhi</option>
                        <option>Karnataka</option>
                        <option>Tamil Nadu</option>
                        <option>West Bengal</option>
                        <option>Telangana</option>
                        <option>Gujarat</option>
                        <option>Rajasthan</option>
                        <option>Uttar Pradesh</option>
                        <option>Other</option>
                    </select>
                </div>
                <div class="field">
                    <label>Delivery Instructions</label>
                    <textarea name="instructions" placeholder="E.g. Ring the doorbell twice, leave at door..."></textarea>
                </div>
            </div>
        </div>

        <!-- Payment Mode -->
        <div class="card">
            <div class="card-title">💳 Payment Method</div>
            <div class="payment-options">

                <label class="payment-option selected" id="opt-cod" onclick="selectPayment('COD', this)">
                    <input type="radio" name="payment" value="COD" checked>
                    <div class="radio-dot"></div>
                    <span class="payment-icon">💵</span>
                    <div>
                        <div class="payment-label">Cash on Delivery</div>
                        <div class="payment-sub">Pay when your food arrives</div>
                    </div>
                </label>

                <label class="payment-option" id="opt-upi" onclick="selectPayment('UPI', this)">
                    <input type="radio" name="payment" value="UPI">
                    <div class="radio-dot"></div>
                    <span class="payment-icon">📱</span>
                    <div>
                        <div class="payment-label">UPI / GPay / PhonePe</div>
                        <div class="payment-sub">Instant payment via UPI</div>
                    </div>
                </label>

                <label class="payment-option" id="opt-card" onclick="selectPayment('Card', this)">
                    <input type="radio" name="payment" value="Card">
                    <div class="radio-dot"></div>
                    <span class="payment-icon">💳</span>
                    <div>
                        <div class="payment-label">Credit / Debit Card</div>
                        <div class="payment-sub">Visa, Mastercard, RuPay</div>
                    </div>
                </label>

            </div>
        </div>

    </div>

    <!-- ── Right: Order Summary ── -->
    <div class="summary-panel">
        <div class="summary-card">
            <div class="summary-title">🧾 Order Summary (<%= itemCount %> item<%= itemCount != 1 ? "s" : "" %>)</div>

            <!-- Item List -->
            <% if (cart != null) {
                for (Map.Entry<String,Integer> e : cart.entrySet()) {
                    String item = e.getKey();
                    int qty = e.getValue();
                    if (qty <= 0) continue;
                    int price = prices.getOrDefault(item, 0);
            %>
            <div class="order-item">
                <div>
                    <div class="order-item-name"><%= item %></div>
                    <div class="order-item-qty">× <%= qty %></div>
                </div>
                <div class="order-item-price">₹<%= price * qty %></div>
            </div>
            <%  } } %>

            <hr class="summary-divider">

            <div class="summary-row">
                <span>Subtotal</span>
                <strong>₹<%= subtotal %></strong>
            </div>
            <div class="summary-row">
                <span>Delivery</span>
                <% if (deliveryFee == 0) { %>
                    <span class="free-tag">FREE</span>
                <% } else { %>
                    <span class="paid-tag">₹<%= deliveryFee %></span>
                <% } %>
            </div>
            <div class="summary-row">
                <span>Tax</span>
                <span style="color:rgba(255,255,255,0.4);">Included</span>
            </div>

            <!-- ── Coupon Code ── -->
            <div style="margin: 0 0 16px;">
                <div style="font-size:13px; font-weight:700; color:rgba(255,255,255,0.5); text-transform:uppercase; letter-spacing:0.5px; margin-bottom:8px;">🎁 Promo / Coupon Code</div>
                <div style="display:flex; gap:8px;">
                    <input type="text" id="couponInput"
                           placeholder="Enter code (e.g. SAVE50)"
                           style="flex:1; padding:11px 14px; border-radius:10px; border:1.5px solid rgba(255,255,255,0.12);
                                  background:rgba(255,255,255,0.06); color:#fff; font-family:inherit; font-size:14px; outline:none;"
                           oninput="this.value=this.value.toUpperCase()">
                    <button onclick="applyCoupon()" id="couponBtn"
                            style="padding:11px 16px; background:linear-gradient(135deg,#FF416C,#FF4B2B); color:#fff;
                                   border:none; border-radius:10px; font-weight:700; font-size:13px; font-family:inherit;
                                   cursor:pointer; white-space:nowrap; transition:opacity 0.2s;">Apply</button>
                </div>
                <div id="couponMsg" style="font-size:13px; font-weight:600; margin-top:8px; display:none;"></div>
            </div>

            <!-- Discount row (hidden until coupon applied) -->
            <div id="discountRow" class="summary-row" style="display:none; color:#2ed573;">
                <span>🎁 Discount</span>
                <strong id="discountAmt" style="color:#2ed573;">-₹0</strong>
            </div>

            <div class="summary-grand">
                <span>Total</span>
                <span class="amount" id="grandTotalDisplay">₹<%= grandTotal %></span>
            </div>

            <button type="submit" class="btn-order" id="placeOrderBtn">
                Place Order · ₹<%= grandTotal %>
            </button>
            <script>
                // Initial check
                document.addEventListener('DOMContentLoaded', function() {
                    updateBtnText('COD');
                });

                function updateBtnText(mode) {
                    var btn = document.getElementById('placeOrderBtn');
                    btn.innerHTML = '🚀 Proceed to Payment · ₹<%= grandTotal %>';
                }
            </script>
            <div class="error-msg" id="formError"></div>

            <p style="text-align:center; font-size:12px; color:rgba(255,255,255,0.25); margin-top:14px;">
                🔒 Your information is encrypted & secure
            </p>
        </div>
    </div>

</div>
</form>

<script>
function selectPayment(mode, el) {
    document.querySelectorAll('.payment-option').forEach(function(o) { o.classList.remove('selected'); });
    el.classList.add('selected');
    document.getElementById('paymentModeInput').value = mode;
    updateBtnText(mode);
}

// ── Coupon Logic ───────────────────────────────────────────────────
var appliedDiscount = 0;
var baseTotal = <%= grandTotal %>;

function applyCoupon() {
    var code = document.getElementById('couponInput').value.trim();
    var btn  = document.getElementById('couponBtn');
    var msg  = document.getElementById('couponMsg');
    if (!code) { showCouponMsg('Please enter a coupon code.', '#FF4757'); return; }

    btn.disabled = true;
    btn.textContent = '...';

    var xhr = new XMLHttpRequest();
    xhr.open('POST', 'CouponServlet', true);
    xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4) {
            btn.disabled = false;
            btn.textContent = 'Apply';
            try {
                var res = JSON.parse(xhr.responseText);
                if (res.valid) {
                    appliedDiscount = res.discount;
                    var newTotal = baseTotal - appliedDiscount;
                    document.getElementById('discountRow').style.display = 'flex';
                    document.getElementById('discountAmt').textContent = '-\u20b9' + appliedDiscount;
                    document.getElementById('grandTotalDisplay').textContent = '\u20b9' + newTotal;
                    document.getElementById('placeOrderBtn').textContent = '\ud83d\ude80 Proceed to Payment \u00b7 \u20b9' + newTotal;
                    showCouponMsg('\u2705 ' + res.message, '#2ed573');
                    document.getElementById('couponInput').disabled = true;
                    btn.disabled = true;
                    btn.textContent = 'Applied!';
                    btn.style.background = '#2ed573';
                } else {
                    showCouponMsg('\u274c ' + res.message, '#FF4757');
                }
            } catch(e) { showCouponMsg('Server error.', '#FF4757'); }
        }
    };
    xhr.send('code=' + encodeURIComponent(code) + '&subtotal=<%= subtotal %>');
}

function showCouponMsg(msg, color) {
    var el = document.getElementById('couponMsg');
    el.textContent = msg;
    el.style.color = color;
    el.style.display = 'block';
}

function validateForm() {
    var name    = document.getElementById('fullName').value.trim();
    var phone   = document.getElementById('phone').value.trim();
    var address = document.getElementById('address').value.trim();
    var city    = document.getElementById('city').value.trim();
    var pincode = document.getElementById('pincode').value.trim();
    var errorEl = document.getElementById('formError');

    if (!name) { showError('Please enter your full name.'); return false; }
    if (!/^\d{10}$/.test(phone)) { showError('Please enter a valid 10-digit phone number.'); return false; }
    if (!address) { showError('Please enter your delivery address.'); return false; }
    if (!city)    { showError('Please enter your city.'); return false; }
    if (!/^\d{6}$/.test(pincode)) { showError('Please enter a valid 6-digit PIN code.'); return false; }

    // Animate button
    var btn = document.getElementById('placeOrderBtn');
    btn.disabled    = true;
    btn.textContent = '⏳ Placing your order...';
    return true;
}

function showError(msg) {
    var el = document.getElementById('formError');
    el.textContent = '⚠ ' + msg;
    el.style.display = 'block';
    setTimeout(function() { el.style.display = 'none'; }, 5000);
}
</script>

</body>
</html>
