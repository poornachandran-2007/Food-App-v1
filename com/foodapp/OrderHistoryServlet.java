package com.foodapp;

import java.io.*;
import java.sql.*;
import java.util.*;
import javax.servlet.*;
import javax.servlet.http.*;

public class OrderHistoryServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String userEmail = (String) session.getAttribute("user");
        String trackId   = request.getParameter("trackId");

        try (Connection con = DBConnection.getConnection()) {
            
            // ── If tracking a specific order ─────────────────────────────────
            if (trackId != null && !trackId.isEmpty()) {
                PreparedStatement ps = con.prepareStatement(
                    "SELECT * FROM orders WHERE id = ? AND user_email = ?"
                );
                ps.setInt(1, Integer.parseInt(trackId));
                ps.setString(2, userEmail);
                ResultSet rs = ps.executeQuery();
                
                if (rs.next()) {
                    // ── JSON format for AJAX polling ──
                    String format = request.getParameter("format");
                    if ("json".equals(format)) {
                        response.setContentType("application/json;charset=UTF-8");
                        String status = rs.getString("status");
                        double total  = rs.getDouble("total");
                        response.getWriter().print(
                            "{\"status\":\"" + status.replace("\"", "\\\"") + "\","
                            + "\"total\":" + total + "}"
                        );
                        return;
                    }
                    setOrderAttributes(request, rs);
                    request.getRequestDispatcher("track.jsp").forward(request, response);
                } else {
                    response.sendRedirect("OrderHistoryServlet?error=notfound");
                }
                return;
            }

            // ── Otherwise, list all orders ───────────────────────────────────
            PreparedStatement ps = con.prepareStatement(
                "SELECT * FROM orders WHERE user_email = ? ORDER BY id DESC"
            );
            ps.setString(1, userEmail);
            ResultSet rs = ps.executeQuery();

            List<Map<String, Object>> ordersList = new ArrayList<>();
            while (rs.next()) {
                Map<String, Object> order = new HashMap<>();
                order.put("id", rs.getInt("id"));
                order.put("total", rs.getDouble("total"));
                order.put("status", rs.getString("status"));
                order.put("items", rs.getString("items_summary"));
                order.put("address", rs.getString("delivery_address"));
                order.put("payment", rs.getString("payment_mode"));
                // Timestamp can be added if column exists
                ordersList.add(order);
            }
            request.setAttribute("ordersList", ordersList);
            request.getRequestDispatcher("orders.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("home.jsp?error=db");
        }
    }

    private void setOrderAttributes(HttpServletRequest request, ResultSet rs) throws SQLException {
        request.setAttribute("orderId",    rs.getInt("id"));
        request.setAttribute("orderTotal", rs.getDouble("total"));
        request.setAttribute("orderStatus",rs.getString("status"));
        request.setAttribute("orderItems", rs.getString("items_summary"));
        request.setAttribute("orderAddr",  rs.getString("delivery_address"));
        request.setAttribute("orderPay",   rs.getString("payment_mode"));
        request.setAttribute("orderName",  rs.getString("full_name"));
    }
}
