<%@page import="com.bank.model.Account"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    Account user = (Account) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("index.html");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CBE Dashboard</title>
    <style>
        body { font-family: 'Segoe UI', Tahoma, sans-serif; background-color: yellowgreen; margin: 0; display: flex; justify-content: center; align-items: center; height: 100vh; }
        .mobile-frame { width: 380px; background-color: #6c3483; height: 680px; border-radius: 25px; display: flex; flex-direction: column; overflow: hidden; box-shadow: 0 15px 35px rgba(0,0,0,0.4); border: 8px solid #333; }
        .header { text-align: center; padding: 25px 15px; color: white; }
        .header img { width: 70px; margin-bottom: 10px; border-radius: 50%; border: 2px solid white; }
        
        /* Alerts */
        .alert { width: 85%; padding: 12px; margin-bottom: 15px; border-radius: 10px; font-size: 14px; text-align: center; font-weight: bold; transition: 0.5s; }
        .alert-success { background-color: #27ae60; color: white; border: 1px solid #1e8449; }
        .alert-danger { background-color: #e74c3c; color: white; border: 1px solid #c0392b; }

        .display-area { background-color: white; margin: 0 20px 15px 20px; flex-grow: 1; border-radius: 15px; display: flex; flex-direction: column; justify-content: center; align-items: center; padding: 20px; text-align: center; }
        .button-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; padding: 5px 20px 20px 20px; }
        .btn { padding: 14px 5px; color: white; text-align: center; text-decoration: none; font-size: 13px; font-weight: bold; border-radius: 10px; transition: 0.2s; border: 1px solid rgba(255,255,255,0.2); }
        .btn-orange { background-color: #f39c12; } .btn-purple { background-color: #8e44ad; } .btn-dark { background-color: #34495e; } .btn-logout { background-color: #c0392b; grid-column: span 2; }
        .btn:hover { opacity: 0.9; }
    </style>
</head>
<body>
<div class="mobile-frame">
    <div class="header">
        <img src="images/cbe_logo.jpg" alt="CBE Logo">
        <h2 style="font-size: 16px;">COMMERCIAL BANK OF ETHIOPIA</h2>
    </div>

    <div class="display-area">
        <%
            String msg = request.getParameter("msg");
            String error = request.getParameter("error");

            // ለሁሉም አይነት ስኬታማ ግብይቶች የሚሰራ መልእክት
            if ("success".equals(msg)) { %>
                <div class="alert alert-success">✅ Transaction Successful!</div>
        <% } 
            // ለክፍያ ስህተቶች
            if ("insufficient".equals(error)) { %>
                <div class="alert alert-danger">❌ Insufficient Balance!</div>
        <% } else if (error != null) { %>
                <div class="alert alert-danger">⚠️ Error: <%= error %></div>
        <% } %>

        <h3 style="color: #6c3483; margin-bottom: 5px;">Welcome, <%= user.getAccountHolder() %></h3>
        <p style="color: #777; font-size: 13px;">Safe and secure banking at your fingertips. Choose a service below.</p>
    </div>

    <div class="button-grid">
        <a href="airtime.jsp" class="btn btn-orange">Airtime</a>
        <a href="transfer_cbe.jsp" class="btn btn-purple">Transfer CBE</a>
        <a href="account_details.jsp" class="btn btn-dark">My Account</a>
        <a href="cbe_birr.jsp" class="btn btn-purple">CBE Birr</a>
        <a href="other_bank.jsp" class="btn btn-dark">Other Bank</a>
        <a href="index.html" class="btn btn-logout" onclick="return confirm('Logout?')">Logout System</a>
    </div>
</div>

<script>
    // መልእክቱ ከ 4 ሰከንድ በኋላ እንዲጠፋ
    setTimeout(function() {
        let alerts = document.querySelectorAll('.alert');
        alerts.forEach(a => {
            a.style.opacity = '0';
            setTimeout(() => a.style.display = 'none', 500);
        });
    }, 4000);
</script>

</body>
</html>