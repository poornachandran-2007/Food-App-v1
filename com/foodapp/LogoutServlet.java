package com.foodapp;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

public class LogoutServlet extends HttpServlet {

    // Handles GET request
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();   // destroy session
        }

        // Clear persistent login cookie
        Cookie persistentCookie = new Cookie("foodapp_user", "");
        persistentCookie.setMaxAge(0);
        persistentCookie.setPath("/");
        response.addCookie(persistentCookie);

        response.sendRedirect("index.jsp");  // redirect to home page
    }

    // Handles POST request also (safe method)
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        doGet(request, response);  // call same logic
    }
}