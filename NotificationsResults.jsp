<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page contentType="text/html;charset=UTF-8" %>

<%
    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/midmarks_db",
            "root",
            ""
        );

        // 🔽 ORDER BY result_id DESC → newest on top
        String sql =
            "SELECT student_year, student_sem, smmDepartment, sbatch_year " +
            "FROM results " +
            "WHERE accessibility = 1 " +
            "ORDER BY result_id DESC";

        ps = con.prepareStatement(sql);
        rs = ps.executeQuery();
%>

<!DOCTYPE html>
<html>
<head>
    <title>Results Notifications</title>
    <style>
        body {
            font-family: Arial;
            background-color: #f5f5f5;
        }
        .box {
            width: 60%;
            margin: 30px auto;
            background: white;
            padding: 20px;
            border-radius: 8px;
        }
        .link {
            display: block;
            padding: 12px;
            margin-bottom: 10px;
            background: #e3f2fd;
            text-decoration: none;
            color: #0d47a1;
            border-radius: 5px;
            font-weight: bold;
        }
        .link:hover {
            background: #bbdefb;
        }
        h2 {
            text-align: center;
        }
        .back-button {
            display: inline-block;
            margin-bottom: 15px;
            text-decoration: none;
            background: #1976d2;
            color: white;
            padding: 8px 14px;
            border-radius: 4px;
            font-weight: bold;
        }
        .back-button:hover {
            background: #0d47a1;
        }
    </style>
</head>

<body>
<div class="box">

<a href="index.jsp" class="back-button">&#8592; Back</a>

<h2>📢 Published Results</h2>

<%
        boolean found = false;
        while (rs.next()) {
            found = true;

            String year = rs.getString("student_year");
            String sem = rs.getString("student_sem");
            String dept = rs.getString("smmDepartment");
            String batch = rs.getString("sbatch_year");
%>

    <!-- 🔗 Latest published result appears first -->
    <a class="link"
       href="viewResults.jsp?year=<%=year%>&sem=<%=sem%>&department=<%=dept%>&batchYear=<%=batch%>">

        Year <%=year%> |
        Sem <%=sem%> |
        Dept <%=dept%> |
        Batch <%=batch%>

    </a>

<%
        }

        if (!found) {
%>
    <p style="text-align:center;color:red;">
        No results published yet.
    </p>
<%
        }
%>

</div>
</body>
</html>

<%
    } catch (Exception e) {
        out.println("<pre>" + e + "</pre>");
    } finally {
        if (rs != null) rs.close();
        if (ps != null) ps.close();
        if (con != null) con.close();
    }
%>
