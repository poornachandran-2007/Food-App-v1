<%@ page import="java.sql.*, com.foodapp.DBConnection" %>
<%
    try {
        Connection con = DBConnection.getConnection();
        DatabaseMetaData meta = con.getMetaData();
        ResultSet rs = meta.getColumns(null, null, "users", null);
        out.println("<h3>Columns in 'users' table:</h3><ul>");
        while (rs.next()) {
            out.println("<li>" + rs.getString("COLUMN_NAME") + "</li>");
        }
        out.println("</ul>");
        con.close();
    } catch (Exception e) {
        out.println("Error: " + e.getMessage());
    }
%>
