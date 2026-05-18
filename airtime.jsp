<%@page import="com.bank.model.Account"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // የተጠቃሚውን ሴሽን ማረጋገጥ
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
    <title>CBE Airtime Recharge</title>
    <style>
        body { font-family: 'Segoe UI', Tahoma, sans-serif; background-color: yellowgreen; margin: 0; display: flex; justify-content: center; align-items: center; height: 100vh; }
        .mobile-frame { width: 380px; background-color: #6c3483; height: 720px; border-radius: 30px; display: flex; flex-direction: column; padding: 25px; box-sizing: border-box; color: white; border: 8px solid #2c3e50; box-shadow: 0 20px 50px rgba(0,0,0,0.5); position: relative; }
        
        /* ስልኩ አናት ላይ ያለችዋ ቀዳዳ (Notch) */
        .mobile-frame::after { content: ''; position: absolute; top: 10px; left: 50%; transform: translateX(-50%); width: 60px; height: 5px; background: #2c3e50; border-radius: 10px; }

        .header { text-align: center; margin-bottom: 20px; margin-top: 10px; }
        .header img { width: 65px; border-radius: 50%; border: 2px solid #fff; box-shadow: 0 4px 8px rgba(0,0,0,0.2); }
        
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 6px; font-size: 13px; font-weight: 600; letter-spacing: 0.5px; color: #ffeaa7; }
        input, select { width: 100%; padding: 14px; border-radius: 12px; border: none; box-sizing: border-box; font-size: 15px; background: white; color: #333; outline: none; }
        
        .radio-group { display: flex; gap: 10px; margin-bottom: 15px; background: rgba(0,0,0,0.2); padding: 10px; border-radius: 15px; }
        .radio-item { flex: 1; display: flex; align-items: center; justify-content: center; gap: 8px; cursor: pointer; padding: 8px; border-radius: 10px; transition: 0.3s; font-size: 14px; }
        .radio-item:hover { background: rgba(255,255,255,0.1); }
        
        .btn { width: 100%; padding: 15px; border: none; border-radius: 15px; font-weight: bold; cursor: pointer; text-decoration: none; display: block; text-align: center; font-size: 14px; transition: 0.3s; text-transform: uppercase; letter-spacing: 1px; }
        
        .btn-success { background: linear-gradient(135deg, #2ecc71, #27ae60); color: white; margin-top: 10px; box-shadow: 0 4px 15px rgba(46, 204, 113, 0.3); }
        .btn-success:hover { transform: translateY(-2px); box-shadow: 0 6px 20px rgba(46, 204, 113, 0.4); }

        .btn-back { background: rgba(255, 255, 255, 0.1); color: white; margin-top: 15px; border: 1px solid rgba(255, 255, 255, 0.3); }
        .btn-back:hover { background: rgba(255, 255, 255, 0.2); border-color: white; }

        .disabled-select { background-color: #bdc3c7; cursor: not-allowed; opacity: 0.6; }
    </style>
    
    <script>
        function updatePhoneDisplay() {
            const operator = document.querySelector('input[name="operator"]:checked').value;
            const optionSelect = document.getElementById("option");
            const phoneInput = document.getElementById("phone");

            if (operator === "Safaricom") {
                optionSelect.value = "Another Account";
                optionSelect.disabled = true;
                optionSelect.classList.add("disabled-select");
                phoneInput.readOnly = false;
                // ስልኩ በ 07 እንዲጀምር ፍንጭ ለመስጠት
                if (!phoneInput.value.startsWith("07")) phoneInput.value = "07";
            } else {
                optionSelect.disabled = false;
                optionSelect.classList.remove("disabled-select");
                
                if (optionSelect.value === "My Account") {
                    let myPhone = "<%= user.getPhoneNumber() %>";
                    // ቁጥሩ በ +251 የሚጀምር ከሆነ ወደ 0 መቀየር
                    if(myPhone.startsWith("+251")) myPhone = "0" + myPhone.substring(4);
                    phoneInput.value = myPhone;
                    phoneInput.readOnly = true;
                } else {
                    phoneInput.readOnly = false;
                    if (!phoneInput.value.startsWith("09")) phoneInput.value = "09";
                }
            }
        }

        function validateForm() {
            const phone = document.getElementById("phone").value;
            const operator = document.querySelector('input[name="operator"]:checked').value;

            // 1. የዲጂት ብዛት (በትክክል 10 መሆን አለበት)
            if (phone.length !== 10) {
                alert("❌ Error: Phone number must be exactly 10 digits!");
                return false;
            }

            // 2. የኢትዮ ቴሌኮም (በ 09 መጀመር አለበት)
            if (operator === "Ethio Telecom" && !phone.startsWith("09")) {
                alert("❌ Error: Ethio Telecom numbers must start with 09!");
                return false;
            }

            // 3. የሳፋሪኮም (በ 07 መጀመር አለበት)
            if (operator === "Safaricom" && !phone.startsWith("07")) {
                alert("❌ Error: Safaricom numbers must start with 07!");
                return false;
            }

            return true;
        }

        // ቁጥር ብቻ እንዲቀበልና ከ10 ዲጂት በላይ እንዳይሄድ መቆጣጠሪያ
        function restrictInput(input) {
            input.value = input.value.replace(/[^0-9]/g, ''); // ቁጥር ካልሆነ በስተቀር ሰርዝ
            if (input.value.length > 10) {
                input.value = input.value.slice(0, 10); // 10 ሲሞላ ቁረጥ
            }
        }
    </script>
</head>
<body onload="updatePhoneDisplay()">

<div class="mobile-frame">
    <div class="header">
        <img src="images/cbe_logo.jpg" alt="CBE">
        <h2 style="margin: 10px 0 5px 0; font-size: 22px;">Airtime</h2>
        <p style="font-size: 11px; opacity: 0.7; margin: 0;">Commercial Bank of Ethiopia</p>
    </div>

    <form action="${pageContext.request.contextPath}/AirtimeServlet" method="POST" onsubmit="return validateForm()">
        
        <label>SELECT NETWORK</label>
        <div class="radio-group">
            <label class="radio-item">
                <input type="radio" name="operator" value="Ethio Telecom" checked onclick="updatePhoneDisplay()"> Ethio
            </label>
            <label class="radio-item">
                <input type="radio" name="operator" value="Safaricom" onclick="updatePhoneDisplay()"> Safaricom
            </label>
        </div>

        <div class="form-group">
            <label>RECIPIENT OPTION</label>
            <select name="option" id="option" onchange="updatePhoneDisplay()">
                <option value="Another Account">Another Person</option>
                <option value="My Account">My Phone Number</option>
            </select>
        </div>

        <div class="form-group">
            <label>PHONE NUMBER</label>
            <input type="text" name="phone" id="phone" 
                   required 
                   oninput="restrictInput(this)"
                   placeholder="09... / 07...">
        </div>

        <div class="form-group">
            <label>RECHARGE AMOUNT (ETB)</label>
            <input type="number" name="amount" required min="5" placeholder="Min. 5 ETB">
        </div>

        <div style="margin-top: 30px;">
            <button type="submit" class="btn btn-success">Confirm Recharge</button>
            <a href="dashboard.jsp" class="btn btn-back">⬅ Back to Dashboard</a>
        </div>
    </form>
</div>

</body>
</html>