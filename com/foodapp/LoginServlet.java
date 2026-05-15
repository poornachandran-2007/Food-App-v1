package com.foodapp;

import java.io.*;
import javax.servlet.*;
import javax.servlet.http.*;
import java.sql.*;
import java.security.MessageDigest;

public class LoginServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
                          throws ServletException, IOException {

        String email    = request.getParameter("email");
        String password = request.getParameter("password");
        String remember = request.getParameter("remember");

        Connection con = null;
        try {
            con = DBConnection.getConnection();

            // Explicit null check — getConnection() silently returns null on failure
            if (con == null) {
                log("LoginServlet: DBConnection returned null — check DB credentials/driver");
                response.sendRedirect("login.jsp?error=db");
                return;
            }

            // ── Step 1: Try SHA-256 hashed password ──────────────────────
            String hashedPassword = sha256(password);
            PreparedStatement ps = con.prepareStatement(
                "SELECT * FROM users WHERE email=? AND password=?"
            );
            ps.setString(1, email);
            ps.setString(2, hashedPassword);
            ResultSet rs = ps.executeQuery();

            boolean loginOk = rs.next();

            // ── Step 2: Fallback to plain-text for legacy accounts ────────
            if (!loginOk) {
                rs.close(); ps.close();
                ps = con.prepareStatement(
                    "SELECT * FROM users WHERE email=? AND password=?"
                );
                ps.setString(1, email);
                ps.setString(2, password);   // plain-text
                rs = ps.executeQuery();

                if (rs.next()) {
                    loginOk = true;
                    // Auto-upgrade: store SHA-256 in DB going forward
                    PreparedStatement upd = con.prepareStatement(
                        "UPDATE users SET password=? WHERE email=?"
                    );
                    upd.setString(1, hashedPassword);
                    upd.setString(2, email);
                    upd.executeUpdate();
                    upd.close();
                }
            }

            rs.close(); ps.close();

            if (loginOk) {
                HttpSession session = request.getSession();
                session.setAttribute("user", email);

                if ("on".equals(remember)) {
                    Cookie persistentCookie = new Cookie("foodapp_user", email);
                    persistentCookie.setMaxAge(30 * 24 * 60 * 60);
                    persistentCookie.setPath("/");
                    response.addCookie(persistentCookie);
                }

                if ("admin@foodapp.com".equals(email)) {
                    response.sendRedirect("admin.jsp");
                } else {
                    response.sendRedirect("hotels.jsp");
                }
            } else {
                response.sendRedirect("login.jsp?error=invalid");
            }

        } catch (Exception e) {
            // Print the FULL exception to Tomcat logs for diagnosis
            log("LoginServlet exception: " + e.getClass().getName() + ": " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect("login.jsp?error=server");
        } finally {
            if (con != null) { try { con.close(); } catch (Exception ignored) {} }
        }
    }

    private String sha256(String input) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(input.getBytes("UTF-8"));
            StringBuilder hex = new StringBuilder();
            for (byte b : hash) hex.append(String.format("%02x", b));
            return hex.toString();
        } catch (Exception e) {
            return input;
        }
    }
}