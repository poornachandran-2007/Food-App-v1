package com.foodapp;

import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.http.*;

/**
 * CouponServlet — validates coupon codes and returns JSON discount info.
 * POST: { code, subtotal } → { valid, discount, message, finalTotal }
 */
public class CouponServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            out.print("{\"valid\":false,\"message\":\"Not logged in.\"}");
            return;
        }

        String code = request.getParameter("code");
        String subtotalStr = request.getParameter("subtotal");

        if (code == null || code.trim().isEmpty()) {
            out.print("{\"valid\":false,\"message\":\"Please enter a coupon code.\"}");
            return;
        }

        int subtotal = 0;
        try { subtotal = Integer.parseInt(subtotalStr); } catch (Exception ignored) {}

        code = code.trim().toUpperCase();

        // Hardcoded coupons (also check DB if coupons table exists)
        int discount = 0;
        String message = "";
        boolean valid = false;

        // Check DB first
        try (Connection con = DBConnection.getConnection()) {
            PreparedStatement ps = con.prepareStatement(
                "SELECT * FROM coupons WHERE code=? AND active=1"
            );
            ps.setString(1, code);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                int minOrder = rs.getInt("min_order");
                if (subtotal < minOrder) {
                    out.print("{\"valid\":false,\"message\":\"Minimum order \\u20b9" + minOrder + " required for this coupon.\"}");
                    return;
                }
                String dtype = rs.getString("discount_type");
                int dvalue   = rs.getInt("discount_value");
                int maxDisc  = rs.getInt("max_discount");
                if ("percent".equals(dtype)) {
                    discount = (subtotal * dvalue) / 100;
                    if (maxDisc > 0 && discount > maxDisc) discount = maxDisc;
                    message = dvalue + "% off applied!";
                } else {
                    discount = Math.min(dvalue, subtotal);
                    message = "\u20b9" + discount + " off applied!";
                }
                valid = true;
            }
        } catch (Exception e) {
            // DB table may not exist yet — fall through to hardcoded
        }

        // Fallback hardcoded coupons
        if (!valid) {
            if ("FIRSTORDER".equals(code)) {
                discount = (subtotal * 10) / 100;
                message  = "10% off applied with FIRSTORDER!";
                valid    = true;
            } else if ("SAVE50".equals(code)) {
                discount = Math.min(50, subtotal);
                message  = "\u20b950 off applied with SAVE50!";
                valid    = true;
            } else if ("WELCOME20".equals(code)) {
                if (subtotal < 199) {
                    out.print("{\"valid\":false,\"message\":\"Minimum order \u20b9199 required for WELCOME20.\"}");
                    return;
                }
                discount = Math.min((subtotal * 20) / 100, 100);
                message  = "20% off (max \u20b9100) applied with WELCOME20!";
                valid    = true;
            } else {
                out.print("{\"valid\":false,\"message\":\"Invalid or expired coupon code.\"}");
                return;
            }
        }

        int finalTotal = subtotal - discount;
        out.print("{\"valid\":true,\"discount\":" + discount + ",\"message\":\"" + message
                  + "\",\"finalTotal\":" + finalTotal + "}");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }
}
