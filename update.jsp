<%@ page import="java.util.*" %>
<%
String item = request.getParameter("item");
String action = request.getParameter("action");
Map<String,Integer> cart = (Map<String,Integer>) session.getAttribute("cart");

if(cart != null && item != null) {
    int currentQty = cart.getOrDefault(item, 0);
    
    if("inc".equals(action)){
        currentQty++;
    } else if("dec".equals(action)){
        if(currentQty > 0) currentQty--;
    }
    
    if (currentQty == 0) {
        cart.remove(item);
    } else {
        cart.put(item, currentQty);
    }
    session.setAttribute("cart", cart);
}
response.sendRedirect("cart.jsp");
%>
