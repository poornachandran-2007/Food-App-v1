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

    int total = 0;
    if (cart != null) {
        for (Map.Entry<String, Integer> e : cart.entrySet()) {
            if (e.getValue() > 0) total += prices.getOrDefault(e.getKey(), 0) * e.getValue();
        }
    }
    int deliveryFee = (total > 0 && total < 300) ? 40 : 0;
    int grandTotal  = total + deliveryFee;

    // Check if we have a pending order
    if (session.getAttribute("p_paymentMode") == null) {
        response.sendRedirect("checkout.jsp");
        return;
    }
    String mode = (String) session.getAttribute("p_paymentMode");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Secure Payment — FoodApp</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: 'Outfit', sans-serif;
            background: linear-gradient(135deg, #0f172a 0%, #020617 100%);
            min-height: 100vh;
            color: #f8fafc;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }

        /* ── Glass Container ── */
        .payment-portal {
            width: 100%;
            max-width: 500px;
            background: rgba(30, 41, 59, 0.4);
            backdrop-filter: blur(24px);
            border: 1px solid rgba(255, 255, 255, 0.1);
            border-radius: 28px;
            padding: 32px;
            box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.5);
            animation: slideUp 0.6s cubic-bezier(0.16, 1, 0.3, 1);
        }

        .header { text-align: center; margin-bottom: 30px; }
        .header h1 { font-size: 20px; font-weight: 800; color: #fff; letter-spacing: -0.5px; }
        .header p { font-size: 14px; color: rgba(255,255,255,0.4); margin-top: 4px; }

        .amount-card {
            background: rgba(255, 255, 255, 0.05);
            border-radius: 18px;
            padding: 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            border: 1px solid rgba(255,255,255,0.05);
        }
        .amount-info label { display: block; font-size: 12px; color: rgba(255,255,255,0.5); font-weight: 600; text-transform: uppercase; }
        .amount-info .val { font-size: 26px; font-weight: 800; color: #fff; margin-top: 2px; }
        .pay-tag { background: rgba(59, 130, 246, 0.1); color: #60a5fa; padding: 4px 12px; border-radius: 20px; font-size: 11px; font-weight: 700; border: 1px solid rgba(59,130,246,0.2); }

        /* ── Tabs ── */
        .tabs { display: flex; background: rgba(0,0,0,0.2); padding: 5px; border-radius: 14px; margin-bottom: 25px; }
        .tab { flex: 1; text-align: center; padding: 10px; font-size: 13px; font-weight: 700; color: rgba(255,255,255,0.4); cursor: pointer; border-radius: 10px; transition: 0.2s; }
        .tab.active { background: rgba(255, 255, 255, 0.1); color: #fff; }

        .tab-content { display: none; }
        .tab-content.active { display: block; animation: fadeIn 0.4s ease; }

        /* ── Card Mockup ── */
        .card-view {
            width: 100%; height: 190px;
            background: linear-gradient(135deg, #FF416C, #FF4B2B);
            border-radius: 18px;
            margin-bottom: 25px;
            padding: 24px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            box-shadow: 0 15px 35px rgba(255, 65, 108, 0.3);
            position: relative;
            overflow: hidden;
        }
        .card-view::after {
            content: ''; position: absolute; top: -50%; left: -50%; width: 200%; height: 200%;
            background: radial-gradient(circle, rgba(255,255,255,0.1) 0%, transparent 60%);
        }
        .chip { width: 45px; height: 32px; background: rgba(255,255,255,0.15); border-radius: 6px; }
        .card-number { font-size: 20px; font-weight: 700; color: #fff; letter-spacing: 2px; text-shadow: 0 2px 4px rgba(0,0,0,0.2); }
        .card-bottom { display: flex; justify-content: space-between; align-items: flex-end; }
        .card-holder label, .card-expiry label { display: block; font-size: 10px; text-transform: uppercase; color: rgba(255,255,255,0.6); margin-bottom: 2px; font-weight: 600; }
        .card-holder p, .card-expiry p { font-size: 13px; font-weight: 700; text-transform: uppercase; color: #fff; }

        /* ── Inputs ── */
        .field { margin-bottom: 15px; }
        .field label { display: block; font-size: 11px; color: rgba(255,255,255,0.4); font-weight: 700; text-transform: uppercase; margin-bottom: 6px; }
        .field input {
            width: 100%; padding: 12px 16px; background: rgba(255,255,255,0.06); border: 1.5px solid rgba(255,255,255,0.1);
            border-radius: 12px; color: #fff; font-family: inherit; font-size: 14px; outline: none; transition: 0.2s;
        }
        .field input:focus { border-color: #60a5fa; background: rgba(255,255,255,0.1); }
        .input-row { display: flex; gap: 12px; }

        /* ── Pay Button ── */
        .btn-pay {
            width: 100%; padding: 16px;
            background: linear-gradient(135deg, #3b82f6 0%, #2563eb 100%);
            color: #fff; border: none; border-radius: 14px; font-size: 16px; font-weight: 800;
            cursor: pointer; margin-top: 10px; transition: 0.2s;
            box-shadow: 0 10px 25px rgba(37, 99, 235, 0.3);
        }
        .btn-pay:hover { transform: translateY(-2px); box-shadow: 0 15px 30px rgba(37, 99, 235, 0.4); opacity: 0.9; }

        /* ── Loader ── */
        .overlay {
            position: fixed; top: 0; left: 0; width: 100%; height: 100%;
            background: rgba(2, 6, 23, 0.95);
            display: none; flex-direction: column; align-items: center; justify-content: center;
            z-index: 1000;
        }
        .spinner {
            width: 48px; height: 48px; border: 4px solid rgba(255,255,255,0.1);
            border-top-color: #3b82f6; border-radius: 50%; animation: spin 0.8s linear infinite;
        }
        .overlay p { margin-top: 20px; font-weight: 700; color: #fff; }

        @keyframes spin { to { transform: rotate(360deg); } }
        @keyframes slideUp { from { opacity: 0; transform: translateY(30px); } to { opacity: 1; transform: translateY(0); } }
        @keyframes fadeIn { from { opacity: 0; } to { opacity: 1; } }

        /* UPI Styling */
        .upi-qr {
            width: 100%; aspect-ratio: 1; background: #fff; border-radius: 20px;
            margin-bottom: 20px; display: flex; align-items: center; justify-content: center;
            border: 8px solid rgba(255,255,255,0.05);
        }
        .upi-qr img { width: 80%; opacity: 0.9; filter: grayscale(1); }
    </style>
</head>
<body>

    <div class="payment-portal">
        <div class="header">
            <h1>Secure Checkout</h1>
            <p>Order ID: #PENDING — Verified by FoodApp Pay</p>
        </div>

        <div class="amount-card">
            <div class="amount-info">
                <label>Total Balance Due</label>
                <div class="val">₹<%= grandTotal %>.00</div>
            </div>
            <span class="pay-tag">SIMULATED</span>
        </div>

        <div class="tabs">
            <div class="tab <%= "COD".equals(mode) ? "active" : "" %>" onclick="openTab('cod')">Cash</div>
            <div class="tab <%= "UPI".equals(mode) ? "active" : "" %>" onclick="openTab('upi')">UPI</div>
            <div class="tab <%= "Card".equals(mode) ? "active" : "" %>" onclick="openTab('card')">Card</div>
        </div>

        <!-- ── COD Tab ── -->
        <div id="cod" class="tab-content <%= "COD".equals(mode) ? "active" : "" %>">
            <div style="background: rgba(255,255,255,0.05); border-radius: 20px; padding: 30px; text-align: center; border: 1px solid rgba(255,255,255,0.1); margin-bottom: 25px;">
                <div style="font-size: 50px; margin-bottom: 15px;">💵</div>
                <h2 style="font-size: 18px; color: #fff; margin-bottom: 8px;">Cash on Delivery</h2>
                <p style="font-size: 13px; color: rgba(255,255,255,0.4); line-height: 1.5;">
                    Keep <strong>₹<%= grandTotal %></strong> ready in cash or use any app to pay at the time of delivery.
                </p>
            </div>
            <button class="btn-pay" onclick="simulate(event)">✅ Confirm COD Order</button>
        </div>

        <!-- ── Card Tab ── -->
        <div id="card" class="tab-content <%= "Card".equals(mode) ? "active" : "" %>">
            <div class="card-view">
                <div class="chip"></div>
                <div class="card-number" id="v-number">•••• •••• •••• ••••</div>
                <div class="card-bottom">
                    <div class="card-holder">
                        <label>Card Holder</label>
                        <p id="v-name">Your Name Here</p>
                    </div>
                    <div class="card-expiry">
                        <label>Expires</label>
                        <p id="v-expiry">MM/YY</p>
                    </div>
                </div>
            </div>

            <form id="paymentForm" action="OrderServlet?action=complete" method="POST">
                <div class="field">
                    <label>Card Number</label>
                    <input type="text" id="cNumber" placeholder="4532 0210 1234 5678" maxlength="19" required oninput="syncCard()">
                </div>
                <div class="field">
                    <label>Cardholder Name</label>
                    <input type="text" id="cName" placeholder="JOHN DOE" required oninput="syncCard()">
                </div>
                <div class="input-row">
                    <div class="field" style="flex:1">
                        <label>Expiry Date</label>
                        <input type="text" id="cExpiry" placeholder="MM/YY" maxlength="5" required oninput="syncCard()">
                    </div>
                    <div class="field" style="flex:1">
                        <label>CVV / CVC</label>
                        <input type="password" placeholder="***" maxlength="3" required>
                    </div>
                </div>
                <button type="submit" class="btn-pay" onclick="simulate(event)">Verify & Pay ₹<%= grandTotal %></button>
            </form>
        </div>

        <!-- ── UPI Tab ── -->
        <div id="upi" class="tab-content <%= "UPI".equals(mode) ? "active" : "" %>">
            <div class="upi-qr">
                <!-- Generating a placeholder but nice looking QR box -->
                <div style="text-align:center;">
                    <div style="font-size:40px; margin-bottom:10px;">📱</div>
                    <p style="color:#000; font-size:12px; font-weight:800; text-transform:uppercase;">Scan with any UPI App</p>
                    <p style="color:#666; font-size:11px;">GPay, PhonePe, Paytm, BHIM</p>
                </div>
            </div>
            <div class="field">
                <label>Or enter UPI ID</label>
                <input type="text" placeholder="username@okaxis" id="upiId">
            </div>
            <button class="btn-pay" onclick="simulate(event)">Verify & Pay ₹<%= grandTotal %></button>
        </div>
    </div>

    <!-- Processing Overlay -->
    <div class="overlay" id="loader">
        <div class="spinner"></div>
        <p id="statusMsg">Connecting to secure server...</p>
    </div>

    <script>
        function openTab(id) {
            document.querySelectorAll('.tab').forEach(t => t.classList.remove('active'));
            document.querySelectorAll('.tab-content').forEach(c => c.classList.remove('active'));
            document.querySelector('.tab[onclick="openTab(\''+id+'\')"]').classList.add('active');
            document.getElementById(id).classList.add('active');
        }

        function syncCard() {
            let num = document.getElementById('cNumber').value;
            let name = document.getElementById('cName').value;
            let exp = document.getElementById('cExpiry').value;

            document.getElementById('v-number').innerText = num || '•••• •••• •••• ••••';
            document.getElementById('v-name').innerText = name || 'Your Name Here';
            document.getElementById('v-expiry').innerText = exp || 'MM/YY';
            
            // Auto spacing for number
            if (num.length > 0 && num.length % 5 === 0 && num.charAt(num.length-1) !== ' ') {
                document.getElementById('cNumber').value = num.slice(0, num.length-1) + ' ' + num.charAt(num.length-1);
            }
        }

        function simulate(e) {
            e.preventDefault();
            document.getElementById('loader').style.display = 'flex';
            
            setTimeout(() => {
                document.getElementById('statusMsg').innerText = 'Verifying Transaction...';
            }, 1000);

            setTimeout(() => {
                document.getElementById('statusMsg').innerText = 'Payment Successful! Redirecting...';
            }, 2500);

            setTimeout(() => {
                // Submit hidden form to complete order
                // We reuse the card form or create one for UPI
                var form = document.createElement('form');
                form.method = 'POST';
                form.action = 'OrderServlet?action=complete';
                document.body.appendChild(form);
                form.submit();
            }, 3500);
        }
    </script>
</body>
</html>
