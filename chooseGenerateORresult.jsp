<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Marks Menu</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f4f6f9;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
        }

        .container {
            background: white;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 4px 10px rgba(0,0,0,0.1);
            text-align: center;
        }

        h2 {
            margin-bottom: 30px;
            color: #333;
        }

        button {
            width: 200px;
            padding: 12px;
            margin: 10px;
            font-size: 16px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
        }

        .generate {
            background-color: #007bff;
            color: white;
        }

        .results {
            background-color: #28a745;
            color: white;
        }

        button:hover {
            opacity: 0.9;
        }
    </style>
</head>
<body>
<button class="back-btn" onclick="window.location.href='hodHomePage.jsp'">&larr; Back</button>
    <div class="container">
        <h2>Marks Management</h2>

        <form action="hodsubjectselection.jsp" method="get">
            <button type="submit" class="generate">Generate Marks</button>
        </form>

        <form action="hodResults.jsp.jsp" method="get">
            <button type="submit" class="results">Results</button>
        </form>
    </div>

</body>
</html>
