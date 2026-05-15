<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, com.foodapp.DBConnection" %>
<%
    // ── Session guard ──────────────────────────────────────────────
    if (session.getAttribute("user") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String currentUser = (String) session.getAttribute("user");
    String itemName    = request.getParameter("item");
    String hotel       = request.getParameter("hotel");
    if (itemName == null || itemName.trim().isEmpty()) {
        response.sendRedirect("hotels.jsp");
        return;
    }

    // ── Fetch avg rating & reviews from DB ────────────────────────
    double avgRating    = 0;
    int    totalReviews = 0;
    int[]  starCounts   = new int[6]; // index 1-5
    boolean userHasReview = false;
    int     userRating    = 0;
    String  userComment   = "";

    Connection con = DBConnection.getConnection();
    try {
        PreparedStatement ps1 = con.prepareStatement(
            "SELECT COUNT(*) AS cnt, COALESCE(AVG(rating),0) AS avg, " +
            "SUM(rating=1) AS s1, SUM(rating=2) AS s2, SUM(rating=3) AS s3, " +
            "SUM(rating=4) AS s4, SUM(rating=5) AS s5 " +
            "FROM reviews WHERE item_name=?"
        );
        ps1.setString(1, itemName);
        ResultSet rs1 = ps1.executeQuery();
        if (rs1.next()) {
            totalReviews  = rs1.getInt("cnt");
            avgRating     = rs1.getDouble("avg");
            starCounts[1] = rs1.getInt("s1");
            starCounts[2] = rs1.getInt("s2");
            starCounts[3] = rs1.getInt("s3");
            starCounts[4] = rs1.getInt("s4");
            starCounts[5] = rs1.getInt("s5");
        }
        rs1.close(); ps1.close();

        // Check if current user already reviewed this item
        PreparedStatement ps2 = con.prepareStatement(
            "SELECT rating, comment FROM reviews WHERE item_name=? AND user_email=?"
        );
        ps2.setString(1, itemName);
        ps2.setString(2, currentUser);
        ResultSet rs2 = ps2.executeQuery();
        if (rs2.next()) {
            userHasReview = true;
            userRating    = rs2.getInt("rating");
            userComment   = rs2.getString("comment");
            if (userComment == null) userComment = "";
        }
        rs2.close(); ps2.close();
    } catch(Exception e) {
        e.printStackTrace();
    } finally {
        try { con.close(); } catch(Exception ignore) {}
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reviews — <%= itemName %> | FoodApp</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        body {
            font-family: 'Outfit', sans-serif;
            background: linear-gradient(180deg, #160a2b 0%, #0f1014 100%);
            min-height: 100vh;
            color: #e8eaf0;
        }

        /* ── Navbar ── */
        .navbar {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 15px 30px;
            background: rgba(22, 10, 43, 0.85);
            backdrop-filter: blur(15px);
            border-bottom: 1px solid rgba(255,255,255,0.09);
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

        /* ── Page wrapper ── */
        .page-wrap {
            max-width: 860px;
            margin: 40px auto;
            padding: 0 20px 80px;
        }

        /* ── Hero header ── */
        .review-hero {
            text-align: center;
            margin-bottom: 36px;
            animation: slideUp 0.55s ease;
        }
        .review-hero h1 {
            font-size: 34px;
            font-weight: 800;
            background: linear-gradient(135deg, #FF416C, #FF4B2B);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            margin-bottom: 6px;
        }
        .review-hero .subtitle {
            color: rgba(255,255,255,0.45);
            font-size: 15px;
        }
        .avg-score {
            font-size: 62px;
            font-weight: 800;
            color: #FFFFFF;
            line-height: 1;
            margin: 16px 0 6px;
        }
        .avg-stars {
            font-size: 28px;
            color: #FFD700;
            letter-spacing: 4px;
        }
        .avg-count {
            color: rgba(255,255,255,0.4);
            font-size: 14px;
            margin-top: 6px;
        }

        /* ── Rating bar breakdown ── */
        .rating-breakdown {
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.10);
            border-radius: 20px;
            padding: 24px 28px;
            margin-bottom: 32px;
            animation: slideUp 0.6s ease;
        }
        .rating-breakdown h3 {
            font-size: 15px;
            font-weight: 700;
            color: rgba(255,255,255,0.7);
            margin-bottom: 16px;
            text-transform: uppercase;
            letter-spacing: 0.6px;
        }
        .bar-row {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 10px;
        }
        .bar-label {
            width: 24px;
            text-align: right;
            font-size: 13px;
            color: rgba(255,255,255,0.55);
            font-weight: 600;
            flex-shrink: 0;
        }
        .bar-star { color: #FFD700; font-size: 13px; flex-shrink: 0; }
        .bar-outer {
            flex: 1;
            height: 8px;
            background: rgba(255,255,255,0.08);
            border-radius: 10px;
            overflow: hidden;
        }
        .bar-inner {
            height: 100%;
            background: linear-gradient(90deg, #FF416C, #FF4B2B);
            border-radius: 10px;
            transition: width 0.8s ease;
        }
        .bar-count {
            width: 28px;
            font-size: 12px;
            color: rgba(255,255,255,0.4);
            font-weight: 600;
            flex-shrink: 0;
        }

        /* ── Write review card ── */
        .write-review-card {
            background: rgba(255,255,255,0.05);
            border: 1px solid rgba(255,255,255,0.10);
            border-radius: 20px;
            padding: 28px 32px;
            margin-bottom: 32px;
            animation: slideUp 0.65s ease;
        }
        .write-review-card h2 {
            font-size: 18px;
            font-weight: 700;
            margin-bottom: 20px;
            color: #fff;
        }
        .write-review-card h2 span {
            background: linear-gradient(135deg, #FF416C, #FF4B2B);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        /* Star picker */
        .star-picker {
            display: flex;
            gap: 8px;
            margin-bottom: 18px;
        }
        .star-picker .star {
            font-size: 34px;
            color: rgba(255,255,255,0.2);
            cursor: pointer;
            transition: color 0.18s, transform 0.18s;
            line-height: 1;
            -webkit-user-select: none;
            user-select: none;
        }
        .star-picker .star:hover,
        .star-picker .star.active {
            color: #FFD700;
            transform: scale(1.2);
        }

        /* Textarea */
        #reviewComment {
            width: 100%;
            min-height: 110px;
            padding: 14px 16px;
            border-radius: 14px;
            border: 1.5px solid rgba(255,255,255,0.12);
            background: rgba(255,255,255,0.06);
            color: #fff;
            font-size: 15px;
            font-family: 'Outfit', sans-serif;
            resize: vertical;
            outline: none;
            transition: border-color 0.25s, background 0.25s;
            margin-bottom: 16px;
        }
        #reviewComment::placeholder { color: rgba(255,255,255,0.3); }
        #reviewComment:focus {
            border-color: #FF4757;
            background: rgba(255,255,255,0.09);
            box-shadow: 0 0 0 3px rgba(255,71,87,0.15);
        }
        .char-counter {
            text-align: right;
            font-size: 12px;
            color: rgba(255,255,255,0.3);
            margin-top: -12px;
            margin-bottom: 16px;
        }

        /* Submit button */
        .btn-submit-review {
            background: linear-gradient(135deg, #FF416C, #FF4B2B);
            color: #fff;
            border: none;
            padding: 14px 32px;
            border-radius: 12px;
            font-size: 16px;
            font-weight: 700;
            font-family: 'Outfit', sans-serif;
            cursor: pointer;
            transition: opacity 0.2s, transform 0.2s, box-shadow 0.2s;
            box-shadow: 0 8px 24px rgba(255,65,108,0.3);
        }
        .btn-submit-review:hover {
            opacity: 0.9;
            transform: translateY(-2px);
            box-shadow: 0 12px 30px rgba(255,65,108,0.45);
        }
        .btn-submit-review:disabled {
            opacity: 0.4;
            cursor: not-allowed;
            transform: none;
        }

        #reviewMsg {
            margin-top: 14px;
            font-size: 14px;
            font-weight: 600;
            display: none;
            padding: 10px 16px;
            border-radius: 10px;
        }
        #reviewMsg.success { background: rgba(46,213,115,0.15); color: #2ed573; border: 1px solid rgba(46,213,115,0.3); }
        #reviewMsg.error   { background: rgba(255,65,108,0.15); color: #FF4757; border: 1px solid rgba(255,65,108,0.3); }

        /* Edit notice */
        .edit-notice {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            background: rgba(255,165,2,0.12);
            border: 1px solid rgba(255,165,2,0.25);
            border-radius: 8px;
            padding: 6px 14px;
            font-size: 13px;
            color: #ffa502;
            margin-bottom: 16px;
            font-weight: 600;
        }

        /* ── Reviews list ── */
        .reviews-section h2 {
            font-size: 18px;
            font-weight: 700;
            color: rgba(255,255,255,0.8);
            margin-bottom: 18px;
            border-bottom: 1px solid rgba(255,255,255,0.08);
            padding-bottom: 12px;
        }

        .review-card {
            background: rgba(255,255,255,0.04);
            border: 1px solid rgba(255,255,255,0.08);
            border-radius: 16px;
            padding: 20px 22px;
            margin-bottom: 14px;
            animation: fadeIn 0.4s ease;
            transition: background 0.2s;
        }
        .review-card:hover { background: rgba(255,255,255,0.065); }

        .review-top {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 10px;
            flex-wrap: wrap;
            gap: 8px;
        }
        .reviewer-info { display: flex; align-items: center; gap: 10px; }
        .reviewer-avatar {
            width: 36px; height: 36px;
            border-radius: 50%;
            background: linear-gradient(135deg, #FF416C, #FF4B2B);
            display: flex; align-items: center; justify-content: center;
            font-size: 14px; font-weight: 800;
            color: #fff;
            flex-shrink: 0;
        }
        .reviewer-name { font-size: 14px; font-weight: 700; color: #e0e0e0; }
        .review-date   { font-size: 12px; color: rgba(255,255,255,0.35); }
        .review-stars  { font-size: 18px; color: #FFD700; letter-spacing: 2px; }
        .review-comment {
            font-size: 15px;
            color: rgba(255,255,255,0.65);
            line-height: 1.65;
            margin-top: 6px;
        }

        /* Empty reviews */
        .no-reviews {
            text-align: center;
            padding: 50px 20px;
            color: rgba(255,255,255,0.35);
        }
        .no-reviews .icon { font-size: 48px; display: block; margin-bottom: 12px; }
        .no-reviews p { font-size: 15px; }

        /* Animations */
        @keyframes slideUp {
            from { opacity: 0; transform: translateY(24px); }
            to   { opacity: 1; transform: translateY(0); }
        }
        @keyframes fadeIn {
            from { opacity: 0; }
            to   { opacity: 1; }
        }

        /* Loading spinner */
        .loading-spinner {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            color: rgba(255,255,255,0.4);
            font-size: 14px;
            padding: 30px;
        }
        .spinner {
            width: 22px; height: 22px;
            border: 3px solid rgba(255,255,255,0.1);
            border-top-color: #FF4757;
            border-radius: 50%;
            animation: spin 0.7s linear infinite;
        }
        @keyframes spin { to { transform: rotate(360deg); } }
    </style>
</head>
<body>

<!-- ── Navbar ── -->
<nav class="navbar">
    <span>🍔 <span style="background:linear-gradient(135deg,#FF416C,#FF4B2B);-webkit-background-clip:text;-webkit-text-fill-color:transparent;background-clip:text;">FoodApp</span></span>
    <a href="home.jsp?hotel=<%= hotel != null ? hotel : "all" %>">← Back to Menu</a>
</nav>

<!-- ── Page Content ── -->
<div class="page-wrap">

    <!-- Hero -->
    <div class="review-hero">
        <h1><%= itemName %></h1>
        <div class="subtitle">Customer Ratings & Reviews</div>

        <div class="avg-score" id="avgScore">
            <%= totalReviews > 0 ? String.format("%.1f", avgRating) : "—" %>
        </div>
        <div class="avg-stars" id="avgStars">
            <%
                if (totalReviews > 0) {
                    int fullStars = (int) Math.round(avgRating);
                    for (int s = 1; s <= 5; s++) out.print(s <= fullStars ? "★" : "☆");
                } else {
                    out.print("☆☆☆☆☆");
                }
            %>
        </div>
        <div class="avg-count" id="avgCount">
            <%= totalReviews > 0 ? totalReviews + " review" + (totalReviews != 1 ? "s" : "") : "No reviews yet" %>
        </div>
    </div>

    <%
        // ── Rating Breakdown Bars ──
        if (totalReviews > 0) {
    %>
    <div class="rating-breakdown">
        <h3>Rating Breakdown</h3>
        <% for (int s = 5; s >= 1; s--) {
            int count = starCounts[s];
            double pct = totalReviews > 0 ? (count * 100.0 / totalReviews) : 0;
        %>
        <div class="bar-row">
            <div class="bar-label"><%= s %></div>
            <div class="bar-star">★</div>
            <div class="bar-outer">
                <div class="bar-inner" style="width:<%= String.format("%.1f", pct) %>%"></div>
            </div>
            <div class="bar-count"><%= count %></div>
        </div>
        <% } %>
    </div>
    <% } %>

    <!-- ── Write / Edit Review Form ── -->
    <div class="write-review-card">
        <h2><span><%= userHasReview ? "✏️ Edit Your Review" : "⭐ Write a Review" %></span></h2>

        <% if (userHasReview) { %>
        <div class="edit-notice">🔔 You already reviewed this item — editing will replace your previous rating.</div>
        <% } %>

        <!-- Star picker -->
        <div class="star-picker" id="starPicker">
            <span class="star <%= userRating >= 1 ? "active" : "" %>" data-val="1" onclick="setRating(1)">★</span>
            <span class="star <%= userRating >= 2 ? "active" : "" %>" data-val="2" onclick="setRating(2)">★</span>
            <span class="star <%= userRating >= 3 ? "active" : "" %>" data-val="3" onclick="setRating(3)">★</span>
            <span class="star <%= userRating >= 4 ? "active" : "" %>" data-val="4" onclick="setRating(4)">★</span>
            <span class="star <%= userRating >= 5 ? "active" : "" %>" data-val="5" onclick="setRating(5)">★</span>
        </div>
        <input type="hidden" id="selectedRating" value="<%= userRating %>">

        <textarea id="reviewComment" placeholder="Tell others what you think about this dish... (optional, max 500 chars)" maxlength="500" oninput="updateChar(this)"><%= userComment %></textarea>
        <div class="char-counter"><span id="charCount"><%= userComment.length() %></span>/500</div>

        <button class="btn-submit-review" id="submitReviewBtn" onclick="submitReview()">
            <%= userHasReview ? "Update Review" : "Submit Review" %>
        </button>

        <div id="reviewMsg"></div>
    </div>

    <!-- ── Reviews List ── -->
    <div class="reviews-section">
        <h2>💬 All Reviews</h2>
        <div id="reviewsList">
            <div class="loading-spinner">
                <div class="spinner"></div> Loading reviews...
            </div>
        </div>
    </div>

</div>

<script>
var selectedRating = <%= userRating %>;
var currentItem    = '<%= itemName.replace("'", "\\'") %>';
var currentHotel   = '<%= hotel != null ? hotel.replace("'", "\\'") : "all" %>';

// ── Star Picker ──────────────────────────────────────────────────
function setRating(val) {
    selectedRating = val;
    document.getElementById('selectedRating').value = val;
    var stars = document.querySelectorAll('.star-picker .star');
    stars.forEach(function(s) {
        s.classList.toggle('active', parseInt(s.getAttribute('data-val')) <= val);
    });
}

// Hover effects on star picker
document.querySelectorAll('.star-picker .star').forEach(function(star) {
    star.addEventListener('mouseover', function() {
        var hv = parseInt(this.getAttribute('data-val'));
        document.querySelectorAll('.star-picker .star').forEach(function(s) {
            s.style.color = parseInt(s.getAttribute('data-val')) <= hv ? '#FFD700' : 'rgba(255,255,255,0.2)';
        });
    });
    star.addEventListener('mouseleave', function() {
        document.querySelectorAll('.star-picker .star').forEach(function(s) {
            s.style.color = '';
        });
    });
});

// ── Char Counter ─────────────────────────────────────────────────
function updateChar(el) {
    document.getElementById('charCount').textContent = el.value.length;
}

// ── Submit Review ────────────────────────────────────────────────
function submitReview() {
    if (selectedRating < 1) {
        showMsg('Please select a star rating first.', 'error');
        return;
    }
    var comment = document.getElementById('reviewComment').value.trim();
    var btn     = document.getElementById('submitReviewBtn');
    btn.disabled = true;
    btn.textContent = 'Submitting...';

    var xhr = new XMLHttpRequest();
    xhr.open('POST', 'ReviewServlet', true);
    xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4) {
            btn.disabled = false;
            btn.textContent = 'Update Review';
            try {
                var res = JSON.parse(xhr.responseText);
                if (res.success) {
                    showMsg('✅ Review submitted successfully! Thank you.', 'success');
                    loadReviews(); // Refresh list
                    updateSummary();
                } else {
                    showMsg('❌ ' + (res.error || 'Something went wrong.'), 'error');
                }
            } catch(e) {
                showMsg('❌ Unexpected server response.', 'error');
            }
        }
    };
    xhr.send(
        'item=' + encodeURIComponent(currentItem) +
        '&rating=' + selectedRating +
        '&comment=' + encodeURIComponent(comment)
    );
}

function showMsg(msg, type) {
    var el = document.getElementById('reviewMsg');
    el.textContent = msg;
    el.className   = type;
    el.style.display = 'block';
    setTimeout(function() { el.style.display = 'none'; }, 5000);
}

// ── Load Reviews List ────────────────────────────────────────────
function loadReviews() {
    var xhr = new XMLHttpRequest();
    xhr.open('GET', 'ReviewServlet?item=' + encodeURIComponent(currentItem), true);
    xhr.onreadystatechange = function() {
        if (xhr.readyState === 4 && xhr.status === 200) {
            try {
                var reviews = JSON.parse(xhr.responseText);
                renderReviews(reviews);
            } catch(e) {
                document.getElementById('reviewsList').innerHTML =
                    '<p style="text-align:center;color:rgba(255,255,255,0.4)">Could not load reviews.</p>';
            }
        }
    };
    xhr.send();
}

function renderReviews(reviews) {
    var container = document.getElementById('reviewsList');
    if (!reviews || reviews.length === 0) {
        container.innerHTML = '<div class="no-reviews"><span class="icon">💬</span><p>No reviews yet. Be the first to review this dish!</p></div>';
        return;
    }
    var html = '';
    reviews.forEach(function(r) {
        var initial = r.email.charAt(0).toUpperCase();
        html += '<div class="review-card">' +
            '<div class="review-top">' +
                '<div class="reviewer-info">' +
                    '<div class="reviewer-avatar">' + initial + '</div>' +
                    '<div>' +
                        '<div class="reviewer-name">' + escHtml(r.email) + '</div>' +
                        '<div class="review-date">' + escHtml(r.date) + '</div>' +
                    '</div>' +
                '</div>' +
                '<div class="review-stars">' + r.stars + '</div>' +
            '</div>' +
            (r.comment ? '<div class="review-comment">"' + escHtml(r.comment) + '"</div>' : '') +
            '</div>';
    });
    container.innerHTML = html;
}

function escHtml(str) {
    return String(str)
        .replace(/&/g,'&amp;')
        .replace(/</g,'&lt;')
        .replace(/>/g,'&gt;')
        .replace(/"/g,'&quot;');
}

// ── Update Summary After Submission ─────────────────────────────
function updateSummary() {
    // A simple page reload after 1.5s to refresh avg score
    setTimeout(function() { window.location.reload(); }, 1800);
}

// ── Init ─────────────────────────────────────────────────────────
window.addEventListener('DOMContentLoaded', loadReviews);
</script>

</body>
</html>
