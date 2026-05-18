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
<html>
<head>
    <meta charset="UTF-8">
    <title>Transfer to Other Banks</title>
    <style>
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: yellowgreen; margin: 0; display: flex; justify-content: center; align-items: center; height: 100vh; }
        .mobile-frame { width: 380px; background-color: #6c3483; height: 680px; border-radius: 20px; display: flex; flex-direction: column; padding: 25px; box-sizing: border-box; color: white; box-shadow: 0 15px 35px rgba(0,0,0,0.4); border: 6px solid #333; }
        .header { text-align: center; margin-bottom: 20px; }
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 5px; font-size: 13px; opacity: 0.9; }
        input, select { width: 100%; padding: 12px; border-radius: 8px; border: none; box-sizing: border-box; font-size: 15px; outline: none; }
        input:focus { border: 2px solid #f1c40f; }
        
        /* Alert Styles */
        .alert { padding: 12px; border-radius: 8px; margin-bottom: 15px; font-size: 13px; text-align: center; font-weight: bold; }
        .alert-danger { background-color: #e74c3c; color: white; }

        .balance-display { text-align: right; font-size: 14px; margin: 10px 0; color: #f1c40f; font-weight: bold; }
        .btn { width: 100%; padding: 14px; border: none; border-radius: 8px; font-weight: bold; cursor: pointer; font-size: 15px; margin-top: 10px; text-decoration: none; display: inline-block; text-align: center; transition: 0.3s; }
        .btn-send { background-color: #2ecc71; color: white; }
        .btn-send:hover { background-color: #27ae60; transform: scale(0.98); }
        .btn-back { background-color: #34495e; color: white; margin-top: 15px; }
    </style>
</head>
<body>

<div class="mobile-frame">
    <div class="header">
        <h2 style="margin:0;">Other Bank Transfer</h2>
        <p style="font-size:12px; opacity:0.8;">Secure money transfer to other banks</p>
    </div>

    <!-- Error Messaging Section -->
    <%
        String error = request.getParameter("error");
        if ("insufficient".equals(error)) { %>
            <div class="alert alert-danger">❌ Insufficient Balance!</div>
    <% } else if ("invalid_account".equals(error)) { %>
            <div class="alert alert-danger">⚠️ Invalid Receiver Account!</div>
    <% } else if (error != null) { %>
            <div class="alert alert-danger">⚠️ Transaction Failed!</div>
    <% } %>

    <form action="OtherBankServlet" method="POST">
        <div class="form-group">
            <label>Select Destination Bank</label>
            <select name="bankName" required>
                <option value="" disabled selected>Choose a bank...</option>
                <option value="Abyssinia Bank">Abyssinia Bank</option>
                <option value="Awash Bank">Awash Bank</option>
                <option value="Birhan Bank">Birhan Bank</option>
                <option value="Enat Bank">Enat Bank</option>
                <option value="Dashen Bank">Dashen Bank</option>
                <option value="Hibret Bank">Hibret Bank</option>
                <option value="Zemen Bank">Zemen Bank</option>
            </select>
        </div>

        <div class="form-group">
            <label>Receiver Account Number</label>
            <input type="text" name="receiverAcc" placeholder="e.g. 10001234567" required>
        </div>

        <div class="form-group">
            <label>Amount (ETB)</label>
            <input type="number" name="amount" step="0.01" min="1" placeholder="0.00" required>
        </div>

        <div class="balance-display">
            Available: <%= String.format("%.2f", user.getBalance()) %> ETB
        </div>

        <button type="submit" class="btn btn-send">Confirm & Send</button>
        <a href="dashboard.jsp" class="btn btn-back">Back to Dashboard</a>
    </form>
</div>

</body>
</html>