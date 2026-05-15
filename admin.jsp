<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, com.foodapp.DBConnection" %>

<%
    // ── Admin Guard ──────────────────────────────────────────────
    String adminUser = (String) session.getAttribute("user");
    if (adminUser == null || !"admin@foodapp.com".equals(adminUser)) {
        response.sendRedirect("login.jsp");
        return;
    }

    // ── DB Queries ───────────────────────────────────────────────
    Connection con = DBConnection.getConnection();

    // Stat: Total Orders
    int totalOrders = 0;
    double totalRevenue = 0;
    int pendingOrders = 0;
    int deliveredOrders = 0;
    int totalUsers = 0;

    Statement st = con.createStatement();

    ResultSet rs1 = st.executeQuery("SELECT COUNT(*) AS cnt, COALESCE(SUM(total),0) AS rev FROM orders");
    if (rs1.next()) { totalOrders = rs1.getInt("cnt"); totalRevenue = rs1.getDouble("rev"); }

    ResultSet rs2 = st.executeQuery("SELECT COUNT(*) AS cnt FROM orders WHERE status='Pending'");
    if (rs2.next()) pendingOrders = rs2.getInt("cnt");

    ResultSet rs3 = st.executeQuery("SELECT COUNT(*) AS cnt FROM orders WHERE status='Delivered'");
    if (rs3.next()) deliveredOrders = rs3.getInt("cnt");

    ResultSet rs4 = st.executeQuery("SELECT COUNT(*) AS cnt FROM users WHERE email != 'admin@foodapp.com'");
    if (rs4.next()) totalUsers = rs4.getInt("cnt");

    // All Orders
    ResultSet rsOrders = st.executeQuery("SELECT id, user_email, total, status FROM orders ORDER BY id DESC");

    // All Users
    ResultSet rsUsers = st.executeQuery("SELECT name, email FROM users WHERE email != 'admin@foodapp.com' ORDER BY id DESC");

    // Total Reviews
    int totalReviews = 0;
    try {
        ResultSet rs5 = st.executeQuery("SELECT COUNT(*) AS cnt FROM reviews");
        if (rs5.next()) totalReviews = rs5.getInt("cnt");
        rs5.close();
    } catch(Exception ign) { /* reviews table may not exist yet */ }

    // All Reviews
    ResultSet rsReviews = null;
    try {
        rsReviews = st.executeQuery("SELECT item_name, user_email, rating, comment, created_at FROM reviews ORDER BY created_at DESC");
    } catch(Exception ign) { /* reviews table may not exist yet */ }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>FoodApp — Admin Dashboard</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        :root {
            --bg-deep:    #0b0d12;
            --bg-card:    rgba(255,255,255,0.04);
            --bg-card2:   rgba(255,255,255,0.07);
            --border:     rgba(255,255,255,0.08);
            --accent:     #FF416C;
            --accent2:    #FF4B2B;
            --green:      #2ed573;
            --yellow:     #ffa502;
            --blue:       #1e90ff;
            --purple:     #a29bfe;
            --text:       #e8eaf0;
            --text-muted: rgba(232,234,240,0.5);
            --sidebar-w:  240px;
        }

        body {
            font-family: 'Inter', sans-serif;
            background: var(--bg-deep);
            color: var(--text);
            min-height: 100vh;
            display: flex;
        }

        /* ── Sidebar ── */
        .sidebar {
            width: var(--sidebar-w);
            background: rgba(255,255,255,0.03);
            border-right: 1px solid var(--border);
            display: flex;
            flex-direction: column;
            position: fixed;
            height: 100vh;
            top: 0; left: 0;
            z-index: 100;
            padding: 28px 0;
        }
        .sidebar-logo {
            display: flex;
            align-items: center;
            gap: 10px;
            padding: 0 24px 28px;
            border-bottom: 1px solid var(--border);
            margin-bottom: 20px;
        }
        .sidebar-logo .logo-icon {
            width: 38px; height: 38px;
            background: linear-gradient(135deg, var(--accent), var(--accent2));
            border-radius: 10px;
            display: flex; align-items: center; justify-content: center;
            font-size: 18px;
        }
        .sidebar-logo .logo-text { font-size: 16px; font-weight: 700; }
        .sidebar-logo .logo-sub  { font-size: 11px; color: var(--text-muted); }

        .nav-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 12px 24px;
            cursor: pointer;
            border-radius: 0;
            color: var(--text-muted);
            font-size: 14px;
            font-weight: 500;
            transition: all 0.2s;
            text-decoration: none;
            border-left: 3px solid transparent;
        }
        .nav-item:hover  { color: var(--text); background: rgba(255,255,255,0.04); }
        .nav-item.active { color: var(--accent); background: rgba(255,65,108,0.08); border-left-color: var(--accent); }
        .nav-item .nav-icon { font-size: 16px; width: 20px; text-align: center; }

        .sidebar-footer {
            margin-top: auto;
            padding: 20px 24px;
            border-top: 1px solid var(--border);
        }
        .admin-badge {
            display: flex; align-items: center; gap: 10px;
        }
        .admin-avatar {
            width: 34px; height: 34px;
            background: linear-gradient(135deg, var(--accent), var(--accent2));
            border-radius: 50%;
            display: flex; align-items: center; justify-content: center;
            font-size: 14px; font-weight: 700;
        }
        .admin-info .name  { font-size: 13px; font-weight: 600; }
        .admin-info .role  { font-size: 11px; color: var(--text-muted); }

        /* ── Main Content ── */
        .main {
            margin-left: var(--sidebar-w);
            flex: 1;
            padding: 32px 36px;
            min-height: 100vh;
        }

        /* ── Top Header ── */
        .top-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 32px;
        }
        .page-title   { font-size: 24px; font-weight: 800; }
        .page-sub     { font-size: 13px; color: var(--text-muted); margin-top: 4px; }
        .header-right { display: flex; align-items: center; gap: 12px; }

        .btn-logout {
            background: rgba(255,65,108,0.12);
            color: var(--accent);
            border: 1px solid rgba(255,65,108,0.3);
            padding: 8px 18px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            text-decoration: none;
            transition: all 0.2s;
        }
        .btn-logout:hover { background: rgba(255,65,108,0.22); }

        /* ── Stat Cards ── */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 18px;
            margin-bottom: 32px;
        }
        .stat-card {
            background: var(--bg-card);
            border: 1px solid var(--border);
            border-radius: 16px;
            padding: 22px 24px;
            position: relative;
            overflow: hidden;
            transition: transform 0.25s, box-shadow 0.25s;
        }
        .stat-card::before {
            content: '';
            position: absolute;
            top: 0; left: 0; right: 0;
            height: 3px;
            border-radius: 16px 16px 0 0;
        }
        .stat-card.red::before    { background: linear-gradient(90deg, var(--accent), var(--accent2)); }
        .stat-card.green::before  { background: linear-gradient(90deg, #2ed573, #1abc9c); }
        .stat-card.yellow::before { background: linear-gradient(90deg, #ffa502, #ff6348); }
        .stat-card.blue::before   { background: linear-gradient(90deg, var(--blue), var(--purple)); }
        .stat-card:hover { transform: translateY(-4px); box-shadow: 0 12px 35px rgba(0,0,0,0.4); }

        .stat-icon {
            width: 42px; height: 42px;
            border-radius: 10px;
            display: flex; align-items: center; justify-content: center;
            font-size: 20px;
            margin-bottom: 14px;
        }
        .stat-card.red    .stat-icon { background: rgba(255,65,108,0.15); }
        .stat-card.green  .stat-icon { background: rgba(46,213,115,0.15); }
        .stat-card.yellow .stat-icon { background: rgba(255,165,2,0.15); }
        .stat-card.blue   .stat-icon { background: rgba(30,144,255,0.15); }

        .stat-label  { font-size: 12px; color: var(--text-muted); font-weight: 500; text-transform: uppercase; letter-spacing: 0.6px; }
        .stat-value  { font-size: 32px; font-weight: 800; margin: 6px 0 2px; line-height: 1; }
        .stat-card.red    .stat-value { color: var(--accent); }
        .stat-card.green  .stat-value { color: var(--green); }
        .stat-card.yellow .stat-value { color: var(--yellow); }
        .stat-card.blue   .stat-value { color: var(--blue); }
        .stat-sub    { font-size: 12px; color: var(--text-muted); }

        /* ── Section Titles ── */
        .section-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 16px;
        }
        .section-title {
            font-size: 17px;
            font-weight: 700;
        }
        .section-badge {
            background: rgba(255,255,255,0.07);
            border: 1px solid var(--border);
            border-radius: 20px;
            padding: 4px 12px;
            font-size: 12px;
            color: var(--text-muted);
        }

        /* ── Tables ── */
        .table-wrap {
            background: var(--bg-card);
            border: 1px solid var(--border);
            border-radius: 16px;
            overflow: hidden;
            margin-bottom: 32px;
        }
        table {
            width: 100%;
            border-collapse: collapse;
        }
        thead th {
            background: rgba(255,255,255,0.04);
            padding: 14px 20px;
            text-align: left;
            font-size: 11px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.8px;
            color: var(--text-muted);
            border-bottom: 1px solid var(--border);
        }
        tbody tr {
            border-bottom: 1px solid var(--border);
            transition: background 0.15s;
        }
        tbody tr:last-child { border-bottom: none; }
        tbody tr:hover      { background: rgba(255,255,255,0.03); }
        tbody td {
            padding: 14px 20px;
            font-size: 14px;
            vertical-align: middle;
        }

        /* ── Status Badge ── */
        .badge {
            display: inline-block;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }
        .badge-pending   { background: rgba(255,165,2,0.15);  color: var(--yellow); border: 1px solid rgba(255,165,2,0.3); }
        .badge-preparing { background: rgba(52,152,219,0.15); color: #3498db;      border: 1px solid rgba(52,152,219,0.3); }
        .badge-onway     { background: rgba(155,89,182,0.15); color: #9b59b6;      border: 1px solid rgba(155,89,182,0.3); }
        .badge-delivered { background: rgba(46,213,115,0.15); color: var(--green);  border: 1px solid rgba(46,213,115,0.3); }
        .badge-cancelled { background: rgba(255,65,108,0.15); color: var(--accent); border: 1px solid rgba(255,65,108,0.3); }

        /* ── Status Dropdown ── */
        .status-form { display: flex; align-items: center; gap: 8px; }
        .status-select {
            background: rgba(255,255,255,0.06);
            border: 1px solid var(--border);
            color: var(--text);
            padding: 6px 10px;
            border-radius: 8px;
            font-size: 13px;
            font-family: 'Inter', sans-serif;
            cursor: pointer;
            outline: none;
            transition: border-color 0.2s;
        }
        .status-select:focus { border-color: var(--accent); }
        .btn-update {
            background: linear-gradient(135deg, var(--accent), var(--accent2));
            color: #fff;
            border: none;
            padding: 6px 14px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            transition: opacity 0.2s, transform 0.2s;
        }
        .btn-update:hover { opacity: 0.88; transform: translateY(-1px); }

        /* ── User Row Avatar ── */
        .user-avatar {
            width: 32px; height: 32px;
            background: linear-gradient(135deg, var(--blue), var(--purple));
            border-radius: 50%;
            display: inline-flex; align-items: center; justify-content: center;
            font-size: 13px; font-weight: 700;
            margin-right: 10px;
            vertical-align: middle;
        }

        /* ── Toast ── */
        #toast {
            position: fixed;
            bottom: 28px; right: 28px;
            background: linear-gradient(135deg, #2ed573, #1abc9c);
            color: #fff;
            padding: 14px 22px;
            border-radius: 12px;
            font-size: 14px;
            font-weight: 600;
            box-shadow: 0 8px 30px rgba(46,213,115,0.35);
            opacity: 0;
            transform: translateY(20px);
            transition: all 0.35s cubic-bezier(0.25,0.8,0.25,1);
            pointer-events: none;
            z-index: 9999;
        }
        #toast.show { opacity: 1; transform: translateY(0); }

        /* ── Empty State ── */
        .empty-state {
            text-align: center;
            padding: 50px 20px;
            color: var(--text-muted);
        }
        .empty-state .icon { font-size: 42px; margin-bottom: 12px; }
        .empty-state p { font-size: 14px; }
    </style>
</head>
<body>

<!-- ═══════════ SIDEBAR ═══════════ -->
<aside class="sidebar">
    <div class="sidebar-logo">
        <div class="logo-icon">🍔</div>
        <div>
            <div class="logo-text">FoodApp</div>
            <div class="logo-sub">Admin Panel</div>
        </div>
    </div>

    <a href="#orders"  class="nav-item active" onclick="showSection('orders',  this)">
        <span class="nav-icon">📋</span> Orders
    </a>
    <a href="#users"   class="nav-item"        onclick="showSection('users',   this)">
        <span class="nav-icon">👥</span> Users
    </a>
    <a href="#reviews" class="nav-item"        onclick="showSection('reviews', this)">
        <span class="nav-icon">⭐</span> Reviews
    </a>
    <a href="hotels.jsp" class="nav-item">
        <span class="nav-icon">🏠</span> View Site
    </a>

    <div class="sidebar-footer">
        <div class="admin-badge">
            <div class="admin-avatar">A</div>
            <div class="admin-info">
                <div class="name">Admin</div>
                <div class="role">admin@foodapp.com</div>
            </div>
        </div>
    </div>
</aside>

<!-- ═══════════ MAIN ═══════════ -->
<main class="main">

    <!-- Top Header -->
    <div class="top-header">
        <div>
            <div class="page-title">Dashboard Overview</div>
            <div class="page-sub">Welcome back, Admin 👋 — Here's what's happening today.</div>
        </div>
        <div class="header-right">
            <a href="LogoutServlet" class="btn-logout">⏻ Logout</a>
        </div>
    </div>

    <!-- ── Stat Cards ── -->
    <div class="stats-grid" style="grid-template-columns: repeat(5,1fr);">
        <div class="stat-card red">
            <div class="stat-icon">📦</div>
            <div class="stat-label">Total Orders</div>
            <div class="stat-value"><%= totalOrders %></div>
            <div class="stat-sub">All time orders placed</div>
        </div>
        <div class="stat-card green">
            <div class="stat-icon">💰</div>
            <div class="stat-label">Total Revenue</div>
            <div class="stat-value">₹<%= String.format("%.0f", totalRevenue) %></div>
            <div class="stat-sub">Cumulative earnings</div>
        </div>
        <div class="stat-card yellow">
            <div class="stat-icon">⏳</div>
            <div class="stat-label">Pending Orders</div>
            <div class="stat-value"><%= pendingOrders %></div>
            <div class="stat-sub">Awaiting processing</div>
        </div>
        <div class="stat-card blue">
            <div class="stat-icon">👤</div>
            <div class="stat-label">Registered Users</div>
            <div class="stat-value"><%= totalUsers %></div>
            <div class="stat-sub">Active customers</div>
        </div>
        <div class="stat-card" style="--c:#a29bfe;">
            <style>.stat-card:nth-child(5)::before { background: linear-gradient(90deg,#a29bfe,#6c5ce7); }</style>
            <div class="stat-icon" style="background:rgba(162,155,254,0.15);">⭐</div>
            <div class="stat-label">Total Reviews</div>
            <div class="stat-value" style="color:#a29bfe;"><%= totalReviews %></div>
            <div class="stat-sub">Customer ratings</div>
        </div>
    </div>

    <!-- ── Orders Section ── -->
    <div id="section-orders">
        <div class="section-header">
            <div class="section-title">🧾 All Orders</div>
            <span class="section-badge"><%= totalOrders %> total</span>
        </div>

        <div class="table-wrap">
            <%
            boolean hasOrders = false;
            StringBuilder ordersHtml = new StringBuilder();
            while (rsOrders.next()) {
                hasOrders = true;
                int id = rsOrders.getInt("id");
                String email = rsOrders.getString("user_email");
                double total = rsOrders.getDouble("total");
                String status = rsOrders.getString("status");
                if (status == null) status = "Pending";
                String badgeClass = "badge-pending";
                if ("Preparing".equals(status))   badgeClass = "badge-preparing";
                if ("On the Way".equals(status)) badgeClass = "badge-onway";
                if ("Delivered".equals(status))  badgeClass = "badge-delivered";
                if ("Cancelled".equals(status))  badgeClass = "badge-cancelled";
                String initials = email.substring(0, 1).toUpperCase();
                ordersHtml.append("<tr>");
                ordersHtml.append("<td><strong>#").append(id).append("</strong></td>");
                ordersHtml.append("<td><span class='user-avatar'>").append(initials).append("</span>").append(email).append("</td>");
                ordersHtml.append("<td><strong>₹").append(String.format("%.0f", total)).append("</strong></td>");
                ordersHtml.append("<td><span class='badge ").append(badgeClass).append("'>").append(status).append("</span></td>");
                ordersHtml.append("<td>");
                ordersHtml.append("<form class='status-form' method='post' action='AdminServlet' onsubmit='showToast()'>");
                ordersHtml.append("<input type='hidden' name='action' value='updateStatus'>");
                ordersHtml.append("<input type='hidden' name='orderId' value='").append(id).append("'>");
                ordersHtml.append("<select name='status' class='status-select'>");
                ordersHtml.append("<option value='Pending'"     ).append("Pending".equals(status)     ? " selected" : "").append(">Pending</option>");
                ordersHtml.append("<option value='Preparing'"   ).append("Preparing".equals(status)   ? " selected" : "").append(">Preparing</option>");
                ordersHtml.append("<option value='On the Way'" ).append("On the Way".equals(status) ? " selected" : "").append(">On the Way</option>");
                ordersHtml.append("<option value='Delivered'"   ).append("Delivered".equals(status)   ? " selected" : "").append(">Delivered</option>");
                ordersHtml.append("<option value='Cancelled'"   ).append("Cancelled".equals(status)   ? " selected" : "").append(">Cancelled</option>");
                ordersHtml.append("</select>");
                ordersHtml.append("<button type='submit' class='btn-update'>Update</button>");
                ordersHtml.append("</form>");
                ordersHtml.append("</td>");
                ordersHtml.append("</tr>");
            }
            %>
            <% if (!hasOrders) { %>
                <div class="empty-state">
                    <div class="icon">📭</div>
                    <p>No orders yet. Orders will appear here once customers start placing them.</p>
                </div>
            <% } else { %>
            <table>
                <thead>
                    <tr>
                        <th>Order ID</th>
                        <th>Customer</th>
                        <th>Amount</th>
                        <th>Status</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <%= ordersHtml.toString() %>
                </tbody>
            </table>
            <% } %>
        </div>
    </div>

    <!-- ── Users Section ── -->
    <div id="section-users" style="display:none;">
        <div class="section-header">
            <div class="section-title">👥 Registered Users</div>
            <span class="section-badge"><%= totalUsers %> total</span>
        </div>

        <div class="table-wrap">
            <%
            boolean hasUsers = false;
            StringBuilder usersHtml = new StringBuilder();
            while (rsUsers.next()) {
                hasUsers = true;
                String uname = rsUsers.getString("name");
                String uemail = rsUsers.getString("email");
                String uinit = uemail.substring(0, 1).toUpperCase();
                usersHtml.append("<tr>");
                usersHtml.append("<td><span class='user-avatar' style='background:linear-gradient(135deg,#a29bfe,#6c5ce7)'>").append(uinit).append("</span><strong>").append(uname != null ? uname : "—").append("</strong></td>");
                usersHtml.append("<td>").append(uemail).append("</td>");
                usersHtml.append("<td><span class='badge badge-delivered'>Active</span></td>");
                usersHtml.append("</tr>");
            }
            %>
            <% if (!hasUsers) { %>
                <div class="empty-state">
                    <div class="icon">👤</div>
                    <p>No registered users yet.</p>
                </div>
            <% } else { %>
            <table>
                <thead>
                    <tr>
                        <th>Name</th>
                        <th>Email</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                    <%= usersHtml.toString() %>
                </tbody>
            </table>
            <% } %>
        </div>
    </div>
    <!-- ── Reviews Section ── -->
    <div id="section-reviews" style="display:none;">
        <div class="section-header">
            <div class="section-title">⭐ Customer Reviews</div>
            <span class="section-badge"><%= totalReviews %> total</span>
        </div>
        <div class="table-wrap">
        <%
            if (rsReviews == null) {
        %>
            <div class="empty-state">
                <div class="icon">⭐</div>
                <p>Reviews table not found. Run the SQL setup script to create it.</p>
            </div>
        <%
            } else {
                boolean hasReviews = false;
                StringBuilder revHtml = new StringBuilder();
                while (rsReviews.next()) {
                    hasReviews = true;
                    String rItem    = rsReviews.getString("item_name");
                    String rEmail   = rsReviews.getString("user_email");
                    int    rRating  = rsReviews.getInt("rating");
                    String rComment = rsReviews.getString("comment");
                    String rDate    = rsReviews.getString("created_at");
                    if (rDate != null && rDate.length() > 10) rDate = rDate.substring(0,10);
                    // Build stars
                    String starsHtml = "<span style='color:#FFD700;font-size:14px;'>";
                    for (int s=1; s<=5; s++) starsHtml += (s <= rRating ? "★" : "☆");
                    starsHtml += "</span> <span style='color:rgba(255,255,255,0.5);font-size:12px;'>" + rRating + "/5</span>";
                    revHtml.append("<tr>");
                    revHtml.append("<td><strong>").append(rItem).append("</strong></td>");
                    revHtml.append("<td>").append(rEmail).append("</td>");
                    revHtml.append("<td>").append(starsHtml).append("</td>");
                    revHtml.append("<td style='max-width:300px;font-size:13px;color:rgba(232,234,240,0.7);'>").append(rComment != null ? rComment : "<em>—</em>").append("</td>");
                    revHtml.append("<td style='font-size:12px;color:rgba(255,255,255,0.4);'>").append(rDate != null ? rDate : "-").append("</td>");
                    revHtml.append("</tr>");
                }
                if (!hasReviews) {
        %>
            <div class="empty-state">
                <div class="icon">💬</div>
                <p>No reviews yet. They will appear here once customers start rating food items.</p>
            </div>
        <%
                } else {
        %>
            <table>
                <thead>
                    <tr>
                        <th>Food Item</th>
                        <th>Customer</th>
                        <th>Rating</th>
                        <th>Comment</th>
                        <th>Date</th>
                    </tr>
                </thead>
                <tbody><%= revHtml.toString() %></tbody>
            </table>
        <%
                }
                rsReviews.close();
            }
        %>
        </div>
    </div>

</main>

<!-- Toast Notification -->
<div id="toast">✅ Order status updated successfully!</div>

<%
    con.close();
%>

<script>
    function showSection(name, el) {
        document.getElementById('section-orders').style.display  = 'none';
        document.getElementById('section-users').style.display   = 'none';
        document.getElementById('section-reviews').style.display = 'none';
        document.getElementById('section-' + name).style.display = 'block';
        document.querySelectorAll('.nav-item').forEach(function(n) { n.classList.remove('active'); });
        el.classList.add('active');
        event.preventDefault();
    }

    function showToast() {
        var t = document.getElementById('toast');
        t.classList.add('show');
        setTimeout(function() { t.classList.remove('show'); }, 3000);
    }

    // Show toast if redirected after status update
    var urlParams = new URLSearchParams(window.location.search);
    if (urlParams.get('updated') === '1') {
        showToast();
    }
</script>

</body>
</html>