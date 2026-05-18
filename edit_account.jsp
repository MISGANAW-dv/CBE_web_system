<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Edit Account - CBE Admin Panel</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: yellowgreen;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            margin: 0;
        }
        .container {
            background: #fff;
            padding: 30px;
            border-radius: 12px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.1);
            width: 480px;
            border-top: 6px solid #6c5ce7;
        }
        h2 {       
            color: #333;
            text-align: center;
            margin-bottom: 25px;
            padding-bottom: 10px;
            border-bottom: 1px solid #eee;
        }
        .form-group {
            margin-bottom: 18px;
        }
        label {
            display: block;
            font-weight: 600;
            margin-bottom: 5px;
            color: #555;
            font-size: 14px;
        }
        input {
            width: 100%;
            padding: 12px;
            border: 1px solid #ddd;
            border-radius: 6px;
            box-sizing: border-box;
            font-size: 15px;
            transition: all 0.3s;
        }
        input:focus {
            border-color: #6c5ce7;
            box-shadow: 0 0 8px rgba(108, 92, 231, 0.2);
            outline: none;
        }
        input[readonly] {
            background-color: #f9f9f9;
            color: #888;
            cursor: not-allowed;
        }
        .info-text {
            font-size: 11px;
            color: #7f8c8d;
            margin-top: 4px;
            display: block;
        }
        .btn-group {
            display: flex;
            gap: 12px;
            margin-top: 25px;
        }
        button {
            flex: 2;
            padding: 13px;
            border: none;
            border-radius: 6px;
            background: linear-gradient(135deg, #6c5ce7, #a29bfe);
            color: white;
            font-weight: bold;
            font-size: 15px;
            cursor: pointer;
            transition: transform 0.2s;
        }
        button:hover {
            transform: translateY(-1px);
            box-shadow: 0 5px 15px rgba(108, 92, 231, 0.3);
        }
        .btn-back {
            flex: 1;
            background-color: #636e72;
            text-decoration: none;
            color: white;
            text-align: center;
            padding: 13px;
            border-radius: 6px;
            font-weight: bold;
            font-size: 15px;
        }
        .error-msg {
            color: #d63031;
            background: #fab1a0;
            padding: 10px;
            border-radius: 4px;
            margin-bottom: 15px;
            font-size: 13px;
            text-align: center;
            border: 1px solid #ff7675;
        }
    </style>
</head>
<body>

<div class="container">
    <h2>Update Member Profile</h2>

    <% if (request.getAttribute("error") != null) { %>
        <div class="error-msg">
            <%= request.getAttribute("error") %>
        </div>
    <% } %>

    <form action="EditAccountLoaderServlet" method="POST" onsubmit="return validateForm()">
        
        <div class="form-group">
            <label>Account Number</label>
            <input type="text" name="accNum" value="${account.accountNumber}" readonly>
            <span class="info-text">System generated ID (Not editable)</span>
        </div>

        <div class="form-group">
            <label>Full Name</label>
            <input type="text" name="fullName" id="fullName" value="${account.accountHolder}" required>
        </div>

        <div class="form-group">
            <label>Phone Number</label>
            <input type="text" name="phone" id="phone" value="${account.phoneNumber}" 
                   placeholder="+2519xxxxxxxx" required>
            <span class="info-text">Format: +251 followed by 9 digits (e.g., +251912345678)</span>
        </div>

        <div class="form-group">
            <label>Email Address</label>
            <input type="email" name="email" id="email" value="${account.email}" 
                   placeholder="example@gmail.com" required>
        </div>

        <div class="form-group">
            <label>Home Address</label>
            <input type="text" name="address" value="${account.address}" required>
        </div>

        <div class="form-group">
            <label>Update Security PIN (4 Digits)</label>
            <input type="password" name="password" id="password" maxlength="4" 
                   placeholder="Enter 4-digit PIN (Leave blank to keep current)">
            <span class="info-text">PIN must be exactly 4 digits if provided.</span>
        </div>

        <div class="btn-group">
            <a href="admin_dashboard.jsp" class="btn-back">CANCEL</a>
            <button type="submit">UPDATE ACCOUNT</button>
        </div>
    </form>
</div>

<script>
function validateForm() {
    const phone = document.getElementById('phone').value;
    const email = document.getElementById('email').value;
    const password = document.getElementById('password').value;

    // 1. Phone Validation (+251 followed by 9 digits starting with 9)
    // Regex: Starts with +251, then 9, then 8 more digits = 13 characters total
    const phoneRegex = /^\d{10}$/;
    if (!phoneRegex.test(phone)) {
        alert("Invalid Phone Number! It must start with +2519 and have 10 digits in total (e.g., +251911223344)");
        return false;
    }

    // 2. Email Validation (Must be @gmail.com)
    if (!email.toLowerCase().endsWith("@gmail.com")) {
        alert("Only @gmail.com email addresses are allowed!");
        return false;
    }

    // 3. Password/PIN Validation (If not blank, must be 4 digits)
    if (password !== "" && !/^\d{4}$/.test(password)) {
        alert("PIN must be exactly 4 numbers!");
        return false;
    }

    return true;
}
</script>

</body>
</html>