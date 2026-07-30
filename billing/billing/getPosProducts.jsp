<%@ page contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%
response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");

Connection conn = null;
PreparedStatement ps = null;
ResultSet rs = null;

String categoryIdParam = request.getParameter("category_id");
Integer categoryId = null;
if (categoryIdParam != null && !categoryIdParam.isEmpty()) {
    try {
        categoryId = Integer.parseInt(categoryIdParam);
    } catch (NumberFormatException e) {
        categoryId = null;
    }
}

StringBuilder json = new StringBuilder("[");
boolean first = true;

try {
    conn = util.DBConnectionManager.getConnectionFromPool();
    String sql = "SELECT p.id, p.name, p.code, IFNULL(MAX(b.mrp), 0) AS mrp, IFNULL(SUM(b.stock), 0) AS stock " +
                 "FROM prod_product p " +
                 "LEFT JOIN prod_batch b ON p.id = b.product_id " +
                 "WHERE p.is_active = 1 ";

    if (categoryId != null) {
        sql += "AND p.category_id = ? ";
    }

    sql += "GROUP BY p.id, p.name, p.code ORDER BY p.name";

    ps = conn.prepareStatement(sql);
    if (categoryId != null) {
        ps.setInt(1, categoryId);
    }

    rs = ps.executeQuery();

    while (rs.next()) {
        if (!first) json.append(",");
        first = false;

        int id = rs.getInt("id");
        String name = rs.getString("name");
        String code = rs.getString("code");
        if (code == null) code = "";
        double mrp = rs.getDouble("mrp");
        double stock = rs.getDouble("stock");

        json.append("{")
            .append("\"id\":").append(id).append(",")
            .append("\"name\":\"").append(name.replace("\\", "\\\\").replace("\"", "\\\"")).append("\",")
            .append("\"code\":\"").append(code.replace("\\", "\\\\").replace("\"", "\\\"")).append("\",")
            .append("\"price\":").append(mrp).append(",")
            .append("\"stock\":").append(stock)
            .append("}");
    }
} catch (Exception e) {
    out.clear();
    response.setStatus(500);
    out.print("{\"error\":\"" + e.getMessage().replace("\"", "'") + "\"}");
    return;
} finally {
    if (rs != null) try { rs.close(); } catch (SQLException e) { }
    if (ps != null) try { ps.close(); } catch (SQLException e) { }
    if (conn != null) try { conn.close(); } catch (SQLException e) { }
}

json.append("]");
out.print(json.toString());
%>
