package com.foodapp;

import java.io.*;
import java.sql.*;
import java.util.*;
import javax.servlet.*;
import javax.servlet.http.*;

public class OrderServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);

        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        
        // ── 1. If Action is "complete", extract from session and insert ──────────
        if ("complete".equals(action)) {
            finalizeOrder(request, response, session);
            return;
        }

        // ── 2. Otherwise, process initial checkout form ──────────────────────────
        String userEmail = (String) session.getAttribute("user");
        String fullName     = clean(request.getParameter("fullName"));
        String phone        = clean(request.getParameter("phone"));
        String address      = clean(request.getParameter("address"));
        String city         = clean(request.getParameter("city"));
        String pincode      = clean(request.getParameter("pincode"));
        String state        = clean(request.getParameter("state"));
        String paymentMode  = clean(request.getParameter("paymentMode"));

        // Store details in session temporarily
        session.setAttribute("p_fullName",    fullName);
        session.setAttribute("p_phone",       phone);
        session.setAttribute("p_address",     address);
        session.setAttribute("p_city",        city);
        session.setAttribute("p_pincode",     pincode);
        session.setAttribute("p_state",       state);
        session.setAttribute("p_paymentMode", paymentMode);

        // Always redirect to payment portal for final confirmation
        response.sendRedirect("payment.jsp");
    }

    private void finalizeOrder(HttpServletRequest request, 
                               HttpServletResponse response, 
                               HttpSession session) throws IOException {
        
        String userEmail = (String) session.getAttribute("user");
        
        // Retrieve details from session (or form if action=complete)
        String fullName    = (String) session.getAttribute("p_fullName");
        String phone       = (String) session.getAttribute("p_phone");
        String address     = (String) session.getAttribute("p_address");
        String city        = (String) session.getAttribute("p_city");
        String pincode     = (String) session.getAttribute("p_pincode");
        String state       = (String) session.getAttribute("p_state");
        String paymentMode = (String) session.getAttribute("p_paymentMode");

        if (fullName == null) {
            response.sendRedirect("checkout.jsp");
            return;
        }

        String deliveryAddress = address + ", " + city + " - " + pincode
                               + (state != null && !state.isEmpty() ? ", " + state : "");

        // Re-calculate totals
        Map<String, Integer> cart = (Map<String, Integer>) session.getAttribute("cart");
        Map<String, Integer> pricesMap = new HashMap<>();
        pricesMap.put("VegPizza", 199); pricesMap.put("Burger", 129);  pricesMap.put("Pasta", 149);
        pricesMap.put("FriedRice", 169); pricesMap.put("Sandwich", 99); pricesMap.put("Noodles", 139);
        pricesMap.put("Sushi", 249);    pricesMap.put("Tacos", 179);   pricesMap.put("Salad", 119);
        pricesMap.put("Steak", 399);
        // Tamil Nadu
        pricesMap.put("MasalaDosa", 80);     pricesMap.put("IdliSambar", 50);    pricesMap.put("MeduVada", 40);
        pricesMap.put("VenPongal", 70);      pricesMap.put("ChettinadChicken", 220); pricesMap.put("FilterCoffee", 30);
        pricesMap.put("MalabarParotta", 50); pricesMap.put("KothuParotta", 120);
        // Chinese
        pricesMap.put("EggFriedRice", 150);     pricesMap.put("ChickenFriedRice", 180);
        pricesMap.put("EggNoodles", 150);        pricesMap.put("ChickenNoodles", 180);
        // Sangeetha
        pricesMap.put("SouthIndianMeals", 180); pricesMap.put("SambarRice", 90);
        pricesMap.put("CurdRice", 70);           pricesMap.put("ChickenBiryani", 200);
        pricesMap.put("Chicken65", 160);

        int serverSubtotal = 0;
        StringBuilder itemsSummary = new StringBuilder();
        if (cart != null) {
            for (Map.Entry<String, Integer> e : cart.entrySet()) {
                int qty = e.getValue();
                if (qty > 0) {
                    int price = pricesMap.getOrDefault(e.getKey(), 0);
                    serverSubtotal += price * qty;
                    if (itemsSummary.length() > 0) itemsSummary.append(", ");
                    itemsSummary.append(e.getKey()).append(" x").append(qty);
                }
            }
        }
        int serverDelivery = (serverSubtotal > 0 && serverSubtotal < 300) ? 40 : 0;
        double serverTotal = serverSubtotal + serverDelivery;

        if (serverTotal == 0) {
            response.sendRedirect("cart.jsp");
            return;
        }

        // Insert into DB
        int newOrderId = -1;
        try {
            Connection con = DBConnection.getConnection();
            String sql = "INSERT INTO orders (user_email, total, status, full_name, phone, " +
                         "delivery_address, payment_mode, items_summary) " +
                         "VALUES (?, ?, 'Pending', ?, ?, ?, ?, ?)";
            PreparedStatement ps = con.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            ps.setString(1, userEmail);
            ps.setDouble(2, serverTotal);
            ps.setString(3, fullName);
            ps.setString(4, phone);
            ps.setString(5, deliveryAddress);
            ps.setString(6, paymentMode);
            ps.setString(7, itemsSummary.toString());
            ps.executeUpdate();
            
            ResultSet keys = ps.getGeneratedKeys();
            if (keys.next()) newOrderId = keys.getInt(1);
            keys.close(); ps.close(); con.close();
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("cart.jsp?error=db");
            return;
        }

        // Cleanup
        session.removeAttribute("cart");
        // Remove pending flags
        session.removeAttribute("p_fullName");
        session.removeAttribute("p_phone");
        session.removeAttribute("p_address");
        session.removeAttribute("p_city");
        session.removeAttribute("p_pincode");
        session.removeAttribute("p_state");
        session.removeAttribute("p_paymentMode");

        // Set success info
        session.setAttribute("lastOrderId",    newOrderId);
        session.setAttribute("lastOrderTotal", (int) serverTotal);
        session.setAttribute("lastOrderItems", itemsSummary.toString());
        session.setAttribute("lastOrderAddr",  deliveryAddress);
        session.setAttribute("lastOrderName",  fullName);
        session.setAttribute("lastOrderPay",   paymentMode);

        response.sendRedirect("success.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }

    private String clean(String s) {
        return s != null ? s.trim() : "";
    }
}