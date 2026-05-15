<%@ page import="java.util.*" %>
<link rel="stylesheet" href="css/style.css">

<%
Map<String,Integer> cart =
(Map<String,Integer>) session.getAttribute("cart");

String item = request.getParameter("item");

if(cart != null){
    if (item != null) {
        cart.remove(item);
    } else if ("all".equals(request.getParameter("clear"))) {
        cart.clear();
    }
    session.setAttribute("cart", cart);
}

response.sendRedirect("cart.jsp");
%>