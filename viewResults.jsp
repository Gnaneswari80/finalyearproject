<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" %>

<%
    String sem = request.getParameter("sem");
    String year = request.getParameter("year");
    String department = request.getParameter("department");
    String batchYear = request.getParameter("batchYear");
    String hallticket = request.getParameter("hallticket");
%>

<!DOCTYPE html>
<html>
<head>
<title>Student Internal Marks</title>
<style>
    body { font-family: Arial; background:#f4f6f8; }
    .box { width:90%; margin:30px auto; background:#fff; padding:20px; border-radius:8px; }
    table { width:100%; border-collapse:collapse; margin-top:20px; }
    th, td { border:1px solid #999; padding:8px; text-align:center; }
    th { background:#1976d2; color:white; }
    input { padding:8px; }
    button { padding:8px 16px; background:#1976d2; color:white; border:none; border-radius:4px; }
</style>
</head>

<body>
<div class="box">
<a href="index.jsp" class="back-button">&#8592; Back</a>
<h2 align="center">Internal Marks</h2>

<!-- Hall Ticket Form -->
<form method="post">
    <input type="hidden" name="sem" value="<%=sem%>">
    <input type="hidden" name="year" value="<%=year%>">
    <input type="hidden" name="department" value="<%=department%>">
    <input type="hidden" name="batchYear" value="<%=batchYear%>">

    <b>Hall Ticket:</b>
    <input type="text" name="hallticket" required>
    <button type="submit">Get Marks</button>
</form>

<%
if (hallticket != null && !hallticket.trim().equals("")) {

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    // Subject Name → Internal Mark
    Map<String, Integer> marksMap = new LinkedHashMap<>();

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/midmarks_db","root",""
        );

        // 🔥 FIXED SQL (NO FRAGILE CONDITIONS)
        String sql =
            "SELECT s.subject_name, i.ressub_id, i.internalmark " +
            "FROM internalmarks i " +
            "LEFT JOIN subjects s ON s.subject_id = i.ressub_id " +
            "WHERE i.sid=? AND i.resstudent_sem=? AND i.resstudent_year=? " +
            "AND i.ressbatch_year=? AND i.resDepartment=? " +
            "ORDER BY i.ressub_id";

        ps = con.prepareStatement(sql);
        ps.setString(1, hallticket);
        ps.setString(2, sem);
        ps.setString(3, year);
        ps.setString(4, batchYear);
        ps.setString(5, department);

        rs = ps.executeQuery();

        while (rs.next()) {
            String subject = rs.getString("subject_name");
            if (subject == null || subject.trim().equals("")) {
                subject = rs.getString("ressub_id"); // fallback
            }
            marksMap.put(subject, rs.getInt("internalmark"));
        }

        if (!marksMap.isEmpty()) {
%>

<table>
    <tr>
        <th>Hall Ticket</th>
        <% for (String subject : marksMap.keySet()) { %>
            <th><%= subject %></th>
        <% } %>
    </tr>

    <tr>
        <td><%= hallticket %></td>
        <% for (Integer mark : marksMap.values()) { %>
            <td><%= mark %></td>
        <% } %>
    </tr>
</table>

<%
        } else {
%>
    <p style="color:red;text-align:center;">No marks found</p>
<%
        }

    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        if (rs != null) rs.close();
        if (ps != null) ps.close();
        if (con != null) con.close();
    }
}
%>

</div>
</body>
</html>
