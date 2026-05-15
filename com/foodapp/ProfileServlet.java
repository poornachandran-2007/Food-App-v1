package com.foodapp;

import java.io.*;
import java.sql.*;
import javax.servlet.*;
import javax.servlet.http.*;
import java.security.MessageDigest;

/**
 * ProfileServlet — handles user profile viewing and updates.
 * GET  → forwards to profile.jsp with user details.
 * POST action=updateName     → update display name.
 * POST action=updatePassword → update password (SHA-256 hashed).
 */
public class ProfileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String userEmail = (String) session.getAttribute("user");

        try (Connection con = DBConnection.getConnection()) {
            PreparedStatement ps = con.prepareStatement(
                "SELECT name, email FROM users WHERE email = ?"
            );
            ps.setString(1, userEmail);
            ResultSet rs = ps.executeQuery();

            if (rs.next()) {
                request.setAttribute("profileName",  rs.getString("name"));
                request.setAttribute("profileEmail", rs.getString("email"));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // Pass along any messages
        request.setAttribute("profileMsg",     request.getParameter("msg"));
        request.setAttribute("profileMsgType", request.getParameter("type"));
        request.getRequestDispatcher("profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String userEmail = (String) session.getAttribute("user");
        String action    = request.getParameter("action");

        if ("updateName".equals(action)) {
            String newName = request.getParameter("name");
            if (newName != null && !newName.trim().isEmpty()) {
                try (Connection con = DBConnection.getConnection()) {
                    PreparedStatement ps = con.prepareStatement(
                        "UPDATE users SET name=? WHERE email=?"
                    );
                    ps.setString(1, newName.trim());
                    ps.setString(2, userEmail);
                    ps.executeUpdate();
                    response.sendRedirect("ProfileServlet?msg=Name+updated+successfully!&type=success");
                } catch (Exception e) {
                    e.printStackTrace();
                    response.sendRedirect("ProfileServlet?msg=Error+updating+name.&type=error");
                }
            } else {
                response.sendRedirect("ProfileServlet?msg=Name+cannot+be+empty.&type=error");
            }

        } else if ("updatePassword".equals(action)) {
            String currentPwd = request.getParameter("currentPassword");
            String newPwd     = request.getParameter("newPassword");
            String confirmPwd = request.getParameter("confirmPassword");

            if (newPwd == null || newPwd.length() < 6) {
                response.sendRedirect("ProfileServlet?msg=New+password+must+be+at+least+6+characters.&type=error");
                return;
            }
            if (!newPwd.equals(confirmPwd)) {
                response.sendRedirect("ProfileServlet?msg=Passwords+do+not+match.&type=error");
                return;
            }

            try (Connection con = DBConnection.getConnection()) {
                String hashedCurrent = sha256(currentPwd);
                PreparedStatement check = con.prepareStatement(
                    "SELECT id FROM users WHERE email=? AND password=?"
                );
                check.setString(1, userEmail);
                check.setString(2, hashedCurrent);
                ResultSet rs = check.executeQuery();

                if (!rs.next()) {
                    response.sendRedirect("ProfileServlet?msg=Current+password+is+incorrect.&type=error");
                    return;
                }

                PreparedStatement upd = con.prepareStatement(
                    "UPDATE users SET password=? WHERE email=?"
                );
                upd.setString(1, sha256(newPwd));
                upd.setString(2, userEmail);
                upd.executeUpdate();
                response.sendRedirect("ProfileServlet?msg=Password+changed+successfully!&type=success");

            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("ProfileServlet?msg=Error+changing+password.&type=error");
            }
        } else {
            response.sendRedirect("ProfileServlet");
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
            return input; // fallback
        }
    }
}
