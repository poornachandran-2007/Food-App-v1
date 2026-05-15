package com.foodapp;

import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.http.*;

public class ReviewServlet extends HttpServlet {

    // ── GET: fetch reviews as JSON for a given item ──────────────────────────
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        String itemName = request.getParameter("item");
        if (itemName == null || itemName.trim().isEmpty()) {
            out.print("{\"error\":\"item parameter missing\"}");
            return;
        }

        StringBuilder json = new StringBuilder("[");
        try {
            Connection con = DBConnection.getConnection();
            PreparedStatement ps = con.prepareStatement(
                "SELECT user_email, rating, comment, created_at " +
                "FROM reviews WHERE item_name = ? ORDER BY created_at DESC"
            );
            ps.setString(1, itemName.trim());
            ResultSet rs = ps.executeQuery();

            boolean first = true;
            while (rs.next()) {
                if (!first) json.append(",");
                first = false;
                String email   = rs.getString("user_email");
                int    rating  = rs.getInt("rating");
                String comment = rs.getString("comment");
                String date    = rs.getString("created_at");
                // Build stars string
                String stars = "";
                for (int i = 1; i <= 5; i++) stars += (i <= rating ? "★" : "☆");
                // Mask email
                String masked = email.contains("@")
                    ? email.substring(0, Math.min(3, email.indexOf("@"))) + "***@" + email.split("@")[1]
                    : email;
                json.append("{")
                    .append("\"email\":\"").append(escaped(masked)).append("\",")
                    .append("\"rating\":").append(rating).append(",")
                    .append("\"stars\":\"").append(stars).append("\",")
                    .append("\"comment\":\"").append(escaped(comment)).append("\",")
                    .append("\"date\":\"").append(date != null ? date.substring(0, 10) : "").append("\"")
                    .append("}");
            }
            rs.close(); ps.close(); con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
        json.append("]");
        out.print(json.toString());
    }

    // ── POST: save a new review ───────────────────────────────────────────────
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.print("{\"success\":false,\"error\":\"Not logged in\"}");
            return;
        }

        String userEmail = (String) session.getAttribute("user");
        String itemName  = request.getParameter("item");
        String ratingStr = request.getParameter("rating");
        String comment   = request.getParameter("comment");

        if (itemName == null || ratingStr == null) {
            out.print("{\"success\":false,\"error\":\"Missing fields\"}");
            return;
        }

        int rating;
        try {
            rating = Integer.parseInt(ratingStr.trim());
            if (rating < 1 || rating > 5) throw new NumberFormatException();
        } catch (NumberFormatException e) {
            out.print("{\"success\":false,\"error\":\"Invalid rating\"}");
            return;
        }

        if (comment == null) comment = "";
        comment = comment.trim();
        if (comment.length() > 500) comment = comment.substring(0, 500);

        try {
            Connection con = DBConnection.getConnection();

            // Upsert: one review per user per item
            PreparedStatement check = con.prepareStatement(
                "SELECT id FROM reviews WHERE item_name=? AND user_email=?"
            );
            check.setString(1, itemName.trim());
            check.setString(2, userEmail);
            ResultSet existing = check.executeQuery();

            if (existing.next()) {
                // Update existing review
                int existingId = existing.getInt("id");
                PreparedStatement upd = con.prepareStatement(
                    "UPDATE reviews SET rating=?, comment=?, created_at=NOW() WHERE id=?"
                );
                upd.setInt(1, rating);
                upd.setString(2, comment);
                upd.setInt(3, existingId);
                upd.executeUpdate();
                upd.close();
                out.print("{\"success\":true,\"action\":\"updated\"}");
            } else {
                // Insert new review
                PreparedStatement ins = con.prepareStatement(
                    "INSERT INTO reviews (item_name, user_email, rating, comment, created_at) " +
                    "VALUES (?, ?, ?, ?, NOW())"
                );
                ins.setString(1, itemName.trim());
                ins.setString(2, userEmail);
                ins.setInt(3, rating);
                ins.setString(4, comment);
                ins.executeUpdate();
                ins.close();
                out.print("{\"success\":true,\"action\":\"created\"}");
            }
            existing.close(); check.close(); con.close();
        } catch (Exception e) {
            e.printStackTrace();
            out.print("{\"success\":false,\"error\":\"DB error\"}");
        }
    }

    // Helper: escape JSON string
    private String escaped(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }
}
