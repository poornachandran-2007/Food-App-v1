package com.foodapp;

import java.io.*;
import javax.servlet.*;
import javax.servlet.http.*;
import java.util.*;

public class CartServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
                          throws ServletException, IOException {

        response.setContentType("text/plain");

        HttpSession session = request.getSession();

        HashMap<String,Integer> cart =
            (HashMap<String,Integer>) session.getAttribute("cart");

        if(cart == null){
            cart = new HashMap<>();
        }

        String action = request.getParameter("action");

        // Price Map
        HashMap<String,Integer> prices = new HashMap<>();
        prices.put("VegPizza",199);
        prices.put("Burger",129);
        prices.put("Pasta",149);
        prices.put("FriedRice",169);
        prices.put("Sandwich",99);
        prices.put("Noodles",139);
        prices.put("Sushi",249);
        prices.put("Tacos",179);
        prices.put("Salad",119);
        prices.put("Steak",399);
        // Tamil Nadu items
        prices.put("MasalaDosa",80);
        prices.put("IdliSambar",50);
        prices.put("MeduVada",40);
        prices.put("VenPongal",70);
        prices.put("ChettinadChicken",220);
        prices.put("FilterCoffee",30);
        prices.put("MalabarParotta",50);
        prices.put("KothuParotta",120);
        // Chinese items
        prices.put("EggFriedRice",150);
        prices.put("ChickenFriedRice",180);
        prices.put("EggNoodles",150);
        prices.put("ChickenNoodles",180);
        // Sangeetha items
        prices.put("SouthIndianMeals",180);
        prices.put("SambarRice",90);
        prices.put("CurdRice",70);
        prices.put("ChickenBiryani",200);
        prices.put("Chicken65",160);

        if("bulkAdd".equals(action)) {
            for (String key : prices.keySet()) {
                String qtyStr = request.getParameter(key);
                if (qtyStr != null && !qtyStr.isEmpty()) {
                    int addQty = Integer.parseInt(qtyStr);
                    if (addQty > 0) {
                        int currentQty = cart.getOrDefault(key, 0);
                        cart.put(key, currentQty + addQty);
                    }
                }
            }
            session.setAttribute("cart", cart);

            int total = 0;
            for(String key : cart.keySet()){
                total += cart.get(key) * prices.getOrDefault(key, 0);
            }
            response.getWriter().print("0," + total);
            return;
        }

        // ── Direct Order: store selected items as a fresh temporary cart ──────
        if("directOrder".equals(action)) {
            HashMap<String,Integer> directCart = new HashMap<>();
            for (String key : prices.keySet()) {
                String qtyStr = request.getParameter(key);
                if (qtyStr != null && !qtyStr.isEmpty()) {
                    int addQty = Integer.parseInt(qtyStr);
                    if (addQty > 0) {
                        directCart.put(key, addQty);
                    }
                }
            }
            if (directCart.isEmpty()) {
                response.getWriter().print("error");
                return;
            }
            // Replace session cart with these items for checkout
            session.setAttribute("cart", directCart);
            response.getWriter().print("ok");
            return;
        }

        String item = request.getParameter("item");

        int currentQty = cart.getOrDefault(item, 0);

        if("inc".equals(action)){
            currentQty++;
        }
        else if("dec".equals(action)){
            if(currentQty > 0){
                currentQty--;
            }
        }
        else if("add".equals(action)){
            int addQty = Integer.parseInt(request.getParameter("qty"));
            currentQty += addQty;
        }

        cart.put(item, currentQty);
        session.setAttribute("cart", cart);

        // Price Map was moved up

        int total = 0;

        for(String key : cart.keySet()){
            int q = cart.get(key);
            int p = prices.getOrDefault(key, 0);
            total += q * p;
        }

        // IMPORTANT → always send qty,total
        response.getWriter().print(currentQty + "," + total);
    }
}