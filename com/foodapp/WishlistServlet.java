package com.foodapp;

import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.http.*;

/**
 * WishlistServlet — manages user's wishlisted food items.
 *
 * GET  → returns JSON array of wishlisted item names for current user.
 * POST action=toggle&item=ItemName → toggles wishlist (add if absent, remove if present).
 *      Returns JSON { wishlisted: true/false, item: "ItemName" }
 */
public class WishlistServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            out.print("[]");
            return;
        }

        String userEmail = (String) session.getAttribute("user");

        try (Connection con = DBConnection.getConnection()) {
            PreparedStatement ps = con.prepareStatement(
                "SELECT item_name FROM wishlist WHERE user_email = ? ORDER BY added_at DESC"
            );
            ps.setString(1, userEmail);
            ResultSet rs = ps.executeQuery();

            StringBuilder sb = new StringBuilder("[");
            boolean first = true;
            while (rs.next()) {
                if (!first) sb.append(",");
                sb.append("\"").append(rs.getString("item_name").replace("\"", "\\\"")).append("\"");
                first = false;
            }
            sb.append("]");
            out.print(sb.toString());

        } catch (Exception e) {
            // Table may not exist yet
            out.print("[]");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            out.print("{\"error\":\"Not logged in.\"}");
            return;
        }

        String userEmail = (String) session.getAttribute("user");
        String action    = request.getParameter("action");
        String itemName  = request.getParameter("item");

        if (itemName == null || itemName.trim().isEmpty()) {
            out.print("{\"error\":\"No item specified.\"}");
            return;
        }
        itemName = itemName.trim();

        if ("toggle".equals(action)) {
            try (Connection con = DBConnection.getConnection()) {
                // Check if already wishlisted
                PreparedStatement check = con.prepareStatement(
                    "SELECT id FROM wishlist WHERE user_email=? AND item_name=?"
                );
                check.setString(1, userEmail);
                check.setString(2, itemName);
                ResultSet rs = check.executeQuery();

                boolean isNowWishlisted;
                if (rs.next()) {
                    // Exists — remove it
                    PreparedStatement del = con.prepareStatement(
                        "DELETE FROM wishlist WHERE user_email=? AND item_name=?"
                    );
                    del.setString(1, userEmail);
                    del.setString(2, itemName);
                    del.executeUpdate();
                    isNowWishlisted = false;
                } else {
                    // Not exists — add it
                    PreparedStatement ins = con.prepareStatement(
                        "INSERT INTO wishlist (user_email, item_name) VALUES (?, ?)"
                    );
                    ins.setString(1, userEmail);
                    ins.setString(2, itemName);
                    ins.executeUpdate();
                    isNowWishlisted = true;
                }

                out.print("{\"wishlisted\":" + isNowWishlisted
                          + ",\"item\":\"" + itemName.replace("\"", "\\\"") + "\"}");

            } catch (Exception e) {
                e.printStackTrace();
                out.print("{\"error\":\"Database error. Wishlist table may not exist.\"}");
            }
        } else {
            out.print("{\"error\":\"Unknown action.\"}");
        }
    }
}
