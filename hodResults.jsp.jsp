<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page session="true" %>

<!DOCTYPE html>
<html>
<head>
<title>HOD Internal Marks View</title>

<style>
    body {
        font-family: Arial, sans-serif;
        background: #f4f6f8;
        margin: 0;
        padding: 0;
    }
    .container {
        width: 95%;
        margin: 30px auto;
        background: #ffffff;
        padding: 20px;
        border-radius: 8px;
        box-shadow: 0 0 10px rgba(0,0,0,0.1);
    }
    h2 {
        text-align: center;
        color: #0d47a1;
        margin-bottom: 20px;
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
    table {
        width: 100%;
        border-collapse: collapse;
        margin-top: 20px;
    }
    th, td {
        border: 1px solid #ccc;
        padding: 10px;
        text-align: center;
    }
    th {
        background: #1976d2;
        color: white;
    }
    .publish-btn {
        margin-top: 20px;
        padding: 10px 22px;
        background: #2e7d32;
        color: white;
        border: none;
        border-radius: 4px;
        font-size: 15px;
        font-weight: bold;
        cursor: pointer;
    }
</style>
</head>

<body>
<div class="container">

<%
Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

String sem = (String)session.getAttribute("sem");
String year = (String)session.getAttribute("year");
String batchYear = (String)session.getAttribute("batchYear");
String dept = (String)session.getAttribute("hod_department");

String action = request.getParameter("action");

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/midmarks_db",
        "root",
        ""
    );

    /* ===================== PUBLISH MARKS ===================== */
    if ("publish".equals(action)) {
        ps = con.prepareStatement(
            "INSERT INTO results (student_sem, student_year, sbatch_year, smmDepartment, accessibility) " +
            "VALUES (?,?,?,?,1) ON DUPLICATE KEY UPDATE accessibility=1"
        );
        ps.setString(1, sem);
        ps.setString(2, year);
        ps.setString(3, batchYear);
        ps.setString(4, dept);
        ps.executeUpdate();
        ps.close();
%>
        <script>
            alert("Marks Published Successfully ");
        </script>
<%
    }

    /* ===================== SUBJECTS ===================== */
    Map<String, String> subjects = new LinkedHashMap<>();

    ps = con.prepareStatement(
        "SELECT DISTINCT s.subject_id, s.subject_name " +
        "FROM internalmarks i " +
        "JOIN subjects s ON i.ressub_id = s.subject_id " +
        "WHERE i.resstudent_sem=? AND i.resstudent_year=? " +
        "AND i.ressbatch_year=? AND i.resDepartment=?"
    );
    ps.setString(1, sem);
    ps.setString(2, year);
    ps.setString(3, batchYear);
    ps.setString(4, dept);

    rs = ps.executeQuery();
    while (rs.next()) {
        subjects.put(
            rs.getString("subject_id"),
            rs.getString("subject_name")
        );
    }
    rs.close();
    ps.close();

    /* ===================== STUDENTS ===================== */
    List<String> students = new ArrayList<>();

    ps = con.prepareStatement(
        "SELECT DISTINCT sid FROM internalmarks " +
        "WHERE resstudent_sem=? AND resstudent_year=? " +
        "AND ressbatch_year=? AND resDepartment=?"
    );
    ps.setString(1, sem);
    ps.setString(2, year);
    ps.setString(3, batchYear);
    ps.setString(4, dept);

    rs = ps.executeQuery();
    while (rs.next()) {
        students.add(rs.getString("sid"));
    }
    rs.close();
    ps.close();
%>

<h2>Internal Marks HOD View</h2>
<a href="chooseGenerateORresult.jsp" class="back-button">Back</a>

<form method="post">

<table>
    <tr>
        <th>Student ID</th>
        <% for (String subName : subjects.values()) { %>
            <th><%= subName %></th>
        <% } %>
    </tr>

    <% for (String sid : students) { %>
    <tr>
        <td><%= sid %></td>

        <% for (String subId : subjects.keySet()) {
            int mark = 0;
            ps = con.prepareStatement(
                "SELECT internalmark FROM internalmarks " +
                "WHERE sid=? AND ressub_id=? AND resstudent_sem=? " +
                "AND resstudent_year=? AND ressbatch_year=? AND resDepartment=?"
            );
            ps.setString(1, sid);
            ps.setString(2, subId);
            ps.setString(3, sem);
            ps.setString(4, year);
            ps.setString(5, batchYear);
            ps.setString(6, dept);

            rs = ps.executeQuery();
            if (rs.next()) {
                mark = rs.getInt("internalmark");
            }
            rs.close();
            ps.close();
        %>
            <td><%= mark %></td>
        <% } %>
    </tr>
    <% } %>
</table>

<input type="hidden" name="action" value="publish">
<input type="submit" value="Publish Marks" class="publish-btn">

</form>

<%
} catch (Exception e) {
    out.println("<pre>" + e + "</pre>");
} finally {
    if (con != null) try { con.close(); } catch (Exception e) {}
}
%>

</div>
</body>
</html>
