<%@ page import="java.util.*" %>
<%
    /*  cartBadge.jsp  — include this snippet inside any <head> or right before </body>
        to inject the cart item-count badge styles + JS helper.
        The actual badge HTML goes into the navbar via a shared include.
    */
    HashMap<String,Integer> _cart = (HashMap<String,Integer>) session.getAttribute("cart");
    int _cartCount = 0;
    if (_cart != null) {
        for (int q : _cart.values()) { if (q > 0) _cartCount += q; }
    }
    request.setAttribute("_cartCount", _cartCount);
%>
