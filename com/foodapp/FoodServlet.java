package com.foodapp;

import java.io.*;
import javax.servlet.*;
import javax.servlet.http.*;
import java.sql.*;

public class FoodServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
                         throws ServletException, IOException {

        response.setContentType("text/html");
        PrintWriter out = response.getWriter();

        try {
            Connection con = DBConnection.getConnection();
            Statement stmt = con.createStatement();
            ResultSet rs = stmt.executeQuery("SELECT * FROM food");

            out.println("<h2>Food Items</h2>");

            while(rs.next()) {
                out.println(rs.getString("name") + " - ₹" +
                            rs.getDouble("price") +
                            " <a href='CartServlet?id=" +
                            rs.getInt("id") +
                            "'>Add to Cart</a><br>");
            }

            out.println("<br><a href='home.jsp'>Back</a>");

        } catch(Exception e) {
            e.printStackTrace();
        }
    }
}