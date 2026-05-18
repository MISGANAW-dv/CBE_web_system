<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>CBE - Customer Registration</title>
    <style>
        :root { --cbe-purple: #6c3483; --error-red: #d9534f; }
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: #f1c40f; display: flex; justify-content: center; padding: 40px 0; }
        .container { background: white; padding: 30px; border-radius: 10px; box-shadow: 0 4px 15px rgba(0,0,0,0.1); width: 100%; max-width: 450px; }
        .header { text-align: center; margin-bottom: 25px; }
        .header img { width: 80px; margin-bottom: 10px; }
        .header h2 { color: var(--cbe-purple); margin: 0; font-size: 24px; }
        .form-group { margin-bottom: 15px; }
        label { display: block; font-weight: bold; margin-bottom: 5px; color: #333; font-size: 14px; }
        input { width: 100%; padding: 12px; border: 1px solid #ccc; border-radius: 5px; box-sizing: border-box; font-size: 14px; }
        input:focus { border-color: var(--cbe-purple); outline: none; }
        
        /* ስህተት ያለበት ሳጥን ቀይ እንዲሆን */
        .input-error { border: 2px solid var(--error-red) !important; background-color: #fff8f8; }
        /* ከሳጥኑ ስር የሚወጣ ቀይ ጽሁፍ */
        .err-msg { color: var(--error-red); font-size: 12px; font-weight: bold; margin-top: 4px; display: block; }
        
        .btn-register { width: 100%; padding: 14px; background: var(--cbe-purple); color: white; border: none; border-radius: 5px; font-weight: bold; cursor: pointer; font-size: 16px; margin-top: 10px; }
        .btn-register:hover { background: #5a2b6d; }
        .btn-back { width: 100%; padding: 14px; background-color: #95a5a6; color: white; border: none; border-radius: 5px; font-weight: bold; cursor: pointer; font-size: 16px; margin-top: 10px; text-align: center; display: block; text-decoration: none; }
        .btn-back:hover { background-color: #7f8c8d; }
        .phone-container {
    display: flex;
    align-items: center;
    border: 1px solid #ccc;
    border-radius: 5px;
    background: #fff;
    padding-left: 10px;
}
.phone-prefix {
    font-weight: bold;
    color: #555;
    padding-right: 5px;
    user-select: none; /* እንዳይመረጥ ያደርገዋል */
}
.phone-input {
    border: none !important; /* የውስጠኛው ሳጥን መስመር እንዳይኖረው */
    flex: 1;
}
.phone-input:focus {
    outline: none;
}
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <img src="images/cbe_logo.jpg" alt="CBE Logo">
            <h2>Create New Account</h2>
        </div>

        <form action="RegistrationServlet" method="POST">
           <div class="form-group">
    <label>Account Number (13 Digits)</label>
    <input type="text" 
           name="accNum" 
           id="accNum"
           maxlength="13" 
           minlength="13"
           class="<%= "accNum".equals(request.getAttribute("errorField")) ? "input-error" : "" %>"
           value="${pAcc != null ? pAcc : ''}" 
           placeholder="1000XXXXXXXXX"
           pattern="[0-9]{13}" 
           title="Account number must be exactly 13 digits"
           oninput="this.value = this.value.replace(/[^0-9]/g, '')"
           required>
    
    <% if("accNum".equals(request.getAttribute("errorField"))) { %>
        <span class="err-msg" style="color: #e74c3c; font-size: 12px; font-weight: bold; display: block; mt: 5px;">
            ⚠️ <%= request.getAttribute("errorMessage") %>
        </span>
    <% } %>
</div>

              <div class="form-group">
               <label>Full Name (Letters Only)</label>
            <input type="text" name="fullName" 
             id="fullNameField"
           class="<%= "fullName".equals(request.getAttribute("errorField")) ? "input-error" : "" %>"
           value="${pName}" 
           oninput="validateName(this)"
           placeholder="Enter your full name"
           required>
             <% if("fullName".equals(request.getAttribute("errorField"))) { %>
          <span class="err-msg"><%= request.getAttribute("errorMessage") %></span>
               <% } %>
           </div>

            <div class="form-group">
    <label>Phone Number</label>
    <div class="phone-container <%= "phone".equals(request.getAttribute("errorField")) ? "input-error" : "" %>">
        <span class="phone-prefix">+251</span>
        <input type="text" 
               id="phoneField"
               name="phone" 
               class="phone-input"
               placeholder="9....." 
               maxlength="9" 
               value="${pPhone != null ? pPhone : ''}" 
               oninput="validatePhone(this)"
               required>
                    </div>
              <% if("phone".equals(request.getAttribute("errorField"))) { %>
        <span class="err-msg"><%= request.getAttribute("errorMessage") %></span>
            <% } %>
               <small id="phoneHint" style="color: #666; font-size: 11px;">)</small>
               </div>

              <script>
               function validatePhone(input) {
        // ቁጥር ካልሆነ በስተቀር ሌላ እንዳይጽፍ
             input.value = input.value.replace(/[^0-9]/g, '');

             // በ 9 መጀመሩን ቼክ ማድረግ
              if (input.value.length > 0 && input.value[0] !== '9') {
                   input.value = '';
                 alert("phon nember start with 9!");
             }
             }
                 </script>
<div class="form-group">
    <label>Email Address</label>
    <input type="email" 
           name="email" 
           id="email"
           placeholder="example@mail.com"
           class="<%= "email".equals(request.getAttribute("errorField")) ? "input-error" : "" %>"
           value="${pEmail != null ? pEmail : ''}" 
           style="width: 100%; padding: 12px; border: 2px solid <%= "email".equals(request.getAttribute("errorField")) ? "#e74c3c" : "#eee" %>; border-radius: 10px; outline: none;"
           required>
    
    <%-- ኢሜይሉ አስቀድሞ ካለ የሚመጣ የስህተት መልእክት --%>
    <% if("email".equals(request.getAttribute("errorField"))) { %>
        <span class="err-msg" style="color: #e74c3c; font-size: 12px; font-weight: bold; display: block; margin-top: 5px;">
            ⚠️ <%= request.getAttribute("errorMessage") %>
        </span>
    <% } %>
</div>

            <div class="form-group">
                <label>Residential Address</label>
                <input type="text" name="address" value="${pAddr != null ? pAddr : ''}" required>
            </div>

            <div class="form-group">
                <label>Initial Deposit (Min 100 ETB)</label>
                <input type="number" name="balance" min="100" value="100" required>
            </div>

            <div class="form-group">
                <label>Set 4-Digit PIN</label>
                <input type="password" name="password" maxlength="4"
                       class="<%= "password".equals(request.getAttribute("errorField")) ? "input-error" : "" %>" 
                       required>
                <% if("password".equals(request.getAttribute("errorField"))) { %>
                    <span class="err-msg"><%= request.getAttribute("errorMessage") %></span>
                <% } %>
            </div>

            <button type="submit" class="btn-register">REGISTER NOW</button>
        </form>
        
        <div class="footer-link">
            <button type="button" class="btn-back" onclick="window.location.href='admin_dashboard.jsp'">
                BACK TO DASHBOARD
            </button>
        </div>
    </div>
</body>
</html>