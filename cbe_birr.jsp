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
    <title>CBE Birr Transfer</title>
    <style>
        body { font-family: 'Segoe UI', sans-serif; background-color: yellowgreen; margin: 0; display: flex; justify-content: center; align-items: center; height: 100vh; }
        .mobile-frame { width: 380px; background-color: #6c3483; height: 650px; border-radius: 20px; display: flex; flex-direction: column; padding: 25px; box-sizing: border-box; color: white; box-shadow: 0 10px 25px rgba(0,0,0,0.4); border: 5px solid #333; }
        .header { text-align: center; margin-bottom: 20px; }
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 8px; font-size: 14px; }
        input, select { width: 100%; padding: 12px; border-radius: 8px; border: none; box-sizing: border-box; font-size: 15px; }
        
        /* Alert Styles */
        .alert { padding: 12px; border-radius: 8px; margin-bottom: 15px; font-size: 13px; text-align: center; font-weight: bold; }
        .alert-danger { background-color: #e74c3c; color: white; }
        
        .balance-info { text-align: right; font-size: 14px; margin: 10px 0; font-weight: bold; color: #f1c40f; }
        .btn { width: 100%; padding: 14px; border: none; border-radius: 8px; font-weight: bold; cursor: pointer; font-size: 16px; margin-top: 10px; text-decoration: none; display: inline-block; text-align: center; transition: 0.3s; }
        .btn-send { background-color: #27ae60; color: white; }
        .btn-back { background-color: #34495e; color: white; margin-top: 15px; }
        .btn:hover { opacity: 0.9; transform: scale(0.98); }
    </style>
    <script>
        function togglePhoneField() {
            var option = document.getElementById("option").value;
            var phoneInput = document.getElementById("phone");
            if (option === "My Account") {
                // የስልክ ቁጥሩን የመጀመሪያ 4 ዲጂት (+251) ወደ 0 መቀየር
                let userPhone = "<%= user.getPhoneNumber() %>";
                if(userPhone.startsWith("+251")) {
                    userPhone = "0" + userPhone.substring(4);
                }
                phoneInput.value = userPhone;
                phoneInput.readOnly = true;
                phoneInput.style.backgroundColor = "#dcdde1";
            } else {
                phoneInput.value = "09";
                phoneInput.readOnly = false;
                phoneInput.style.backgroundColor = "white";
            }
        }
    </script>
</head>
<body>

<div class="mobile-frame">
    <div class="header">
        <h2 style="margin: 0;">CBE Birr Transfer</h2>
        <p style="font-size: 12px; opacity: 0.8;">Send money to your wallet</p>
    </div>

    <!-- Error Handling Section -->
    <%
        String error = request.getParameter("error");
        if ("invalid_amount".equals(error) || "insufficient".equals(error)) { %>
            <div class="alert alert-danger">❌ Insufficient Balance!</div>
    <% } else if ("invalid_phone".equals(error)) { %>
            <div class="alert alert-danger">⚠️ Invalid Phone (Use 09...)</div>
    <% } else if (error != null) { %>
            <div class="alert alert-danger">⚠️ Transaction Failed!</div>
    <% } %>

    <form action="CBEBirrServlet" method="POST">
        <div class="form-group">
            <label>Transfer To</label>
            <select name="option" id="option" onchange="togglePhoneField()">
                <option value="Another Account">Another Account</option>
                <option value="My Account">My Account</option>
            </select>
        </div>

        <div class="form-group">
            <label>CBE Birr Phone Number (10 digits)</label>
            <input type="text" name="phone" id="phone" 
                   placeholder="09...." 
                   pattern="09[0-9]{8}" 
                   title="Please enter 10 digits starting with 09"
                   maxlength="10"
                   required>
        </div>

        <div class="form-group">
            <label>Amount (ETB)</label>
            <input type="number" name="amount" required step="0.01" min="1" placeholder="Enter amount">
        </div>

        <div class="balance-info">
            Balance: <%= String.format("%.2f", user.getBalance()) %> ETB
        </div>

        <button type="submit" class="btn btn-send">Send to CBE Birr</button>
        <a href="dashboard.jsp" class="btn btn-back">Back to Dashboard</a>
    </form>
</div>

</body>
</html>