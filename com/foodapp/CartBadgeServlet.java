package com.foodapp;

import java.io.*;
import java.util.*;
import javax.servlet.*;
import javax.servlet.http.*;

/**
 * CartBadgeServlet — lightweight GET endpoint.
 * Returns the total number of items currently in the session cart as plain text.
 * Used by the navbar badge XHR to update the count without a page reload.
 */
public class CartBadgeServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
                         throws ServletException, IOException {

        response.setContentType("text/plain");
        response.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        int count = 0;

        if (session != null) {
            @SuppressWarnings("unchecked")
            HashMap<String, Integer> cart =
                (HashMap<String, Integer>) session.getAttribute("cart");

            if (cart != null) {
                for (int qty : cart.values()) {
                    if (qty > 0) count += qty;
                }
            }
        }

        response.getWriter().print(count);
    }
}
