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
    <title>CBE | Transfer Money</title>
    <style>
    body { 
        font-family: 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; 
        background-color: yellowgreen; 
        display: flex; 
        justify-content: center; 
        align-items: center; 
        min-height: 100vh; 
        margin: 0; 
    }

    /* የሞባይል ፍሬም */
    .mobile-frame { 
        width: 380px; 
        background-color: #6c3483; 
        border-radius: 35px; 
        box-shadow: 0 25px 50px rgba(0,0,0,0.3); 
        overflow: hidden; 
        display: flex; 
        flex-direction: column; 
        border: 10px solid #2d3436; 
    }

    /* ሄደር */
    .header { 
        background: linear-gradient(135deg, #8e44ad, #4a148c); 
        color: white; 
        padding: 40px 20px; 
        text-align: center; 
        border-bottom: 1px solid rgba(255,255,255,0.1);
    }
    .header h2 { 
        margin: 0; 
        font-size: 22px; 
        letter-spacing: 1.5px; 
        text-transform: uppercase; 
        font-weight: 800;
    }

    .content { padding: 30px 25px; }

    /* ስሞች (Labels) - በደንብ እንዲታዩ ነጭ ተደርገዋል */
    label { 
        display: block; 
        margin-bottom: 10px; 
        font-size: 13px; 
        font-weight: 600; 
        color: #ffffff; 
        text-transform: uppercase; 
        letter-spacing: 0.5px;
    }

    .input-group { margin-bottom: 25px; }

    /* የመጻፊያ ሳጥኖች (Inputs) - ንፁህ እና የሚነበቡ */
    input { 
        color: #2d3436; 
        width: 100%; 
        padding: 15px; 
        border: none; 
        background-color: rgba(255, 255, 255, 0.9); /* በደንብ እንዲታይ ነጭ ዳራ */
        border-radius: 12px; 
        box-sizing: border-box; 
        font-size: 16px; 
        font-weight: 500;
        outline: none; 
        transition: all 0.3s ease;
    }
    input:focus { 
        background-color: #ffffff; 
        box-shadow: 0 0 15px rgba(255, 255, 255, 0.3);
    }

    /* Verification Status Box */
    .status-box { 
        margin: -10px 0 20px 0; 
        padding: 12px; 
        border-radius: 10px; 
        text-align: center; 
        font-size: 14px; 
        font-weight: 600;
        background: rgba(0, 0, 0, 0.2);
        color: #ffeaa7; 
    }
    .status-success { background-color: #27ae60; color: white; }
    .status-error { background-color: #e74c3c; color: white; }

    /* Buttons */
    .check-btn { 
        background: yellowgreen; 
        color: #2d3436; 
        border: none; 
        padding: 12px; 
        border-radius: 10px; 
        font-weight: bold; 
        cursor: pointer; 
        margin-top: 10px; 
        width: 100%; 
        transition: 0.3s; 
        text-transform: uppercase;
        font-size: 12px;
    }
    .check-btn:hover { background: #f1c40f; transform: scale(1.02); }

    .btn { 
        width: 100%; 
        padding: 18px; 
        border: none; 
        border-radius: 15px; 
        font-weight: bold; 
        cursor: pointer; 
        font-size: 16px; 
        transition: 0.3s; 
        display: block; 
        text-align: center; 
        text-decoration: none;
        box-sizing: border-box; 
    }
    .btn-transfer { 
        background-color: #f1c40f; 
        color: #2d3436; 
        margin-top: 15px; 
        box-shadow: 0 8px 20px rgba(0,0,0,0.2); 
    }
    .btn-transfer:disabled { 
        background-color: #95a5a6; 
        color: #bdc3c7;
        cursor: not-allowed; 
        box-shadow: none; 
    }
    .btn-transfer:not(:disabled):hover { 
        background-color: #ffffff; 
        transform: translateY(-3px); 
    }

    .btn-back { 
        background: transparent; 
        color: white; 
        margin-top: 15px; 
        border: 2px solid rgba(255,255,255,0.3); 
        font-size: 14px; 
    }
    .btn-back:hover { 
        background: rgba(255,255,255,0.1); 
        border-color: white; 
    }

    .footer-text { 
        text-align: center; 
        padding: 20px; 
        font-size: 11px; 
        color: rgba(255,255,255,0.6); 
        background: rgba(0,0,0,0.1); 
    }
    
    /* Error Messages */
    .alert-msg { 
        padding: 15px; 
        border-radius: 12px; 
        margin-bottom: 20px; 
        text-align: center; 
        font-size: 14px; 
        font-weight: bold; 
        background-color: #e74c3c; 
        color: white; 
        box-shadow: 0 5px 15px rgba(0,0,0,0.2);
    }
</style>
    <script>
        function checkAccount() {
            var accNoField = document.getElementById("receiverAcc");
            var accNo = accNoField.value.trim();
            var statusBox = document.getElementById("statusBox");
            var confirmBtn = document.getElementById("confirmBtn");

            accNo = accNo.replace(/\D/g, ''); 
            accNoField.value = accNo;

            if (accNo.length !== 13) {
                statusBox.innerHTML = "❌ Account number must be exactly 13 digits";
                statusBox.className = "status-box status-error";
                confirmBtn.disabled = true;
                return;
            }

            statusBox.innerHTML = "🔍 Searching system...";
            statusBox.className = "status-box status-pending";

            fetch('SearchAccountServlet?accNo=' + accNo)
                .then(response => response.text())
                .then(name => {
                    name = name.trim();
                    if (name !== "not_found" && name !== "") {
                        statusBox.innerHTML = "✅ Receiver: <b>" + name + "</b>";
                        statusBox.className = "status-box status-success";
                        confirmBtn.disabled = false;
                    } else {
                        statusBox.innerHTML = "❌ Account Not Found!";
                        statusBox.className = "status-box status-error";
                        confirmBtn.disabled = true;
                    }
                })
                .catch(err => {
                    statusBox.innerHTML = "⚠️ Network error, try again";
                    statusBox.className = "status-box status-error";
                });
        }

        function inputChanged() {
            document.getElementById("confirmBtn").disabled = true;
            var statusBox = document.getElementById("statusBox");
            statusBox.innerHTML = "Status: Awaiting Verification";
            statusBox.className = "status-box status-pending";
        }
    </script>
</head>
<body>

<div class="mobile-frame">
    <div class="header">
        <h2>Transfer Funds</h2>
    </div>
    
    <div class="content">
        <%
            String error = request.getParameter("error");
            if("low_balance".equals(error)) { %>
                <div class="alert-msg alert-error">❌ Insufficient balance to complete transfer!</div>
        <%  } else if("self_transfer".equals(error)) { %>
                <div class="alert-msg alert-error">❌ Transferring to your own account is not allowed!</div>
        <%  } else if("not_found".equals(error)) { %>
                <div class="alert-msg alert-error">❌ Receiver account was not found!</div>
        <%  } else if("system_error".equals(error)) { %>
                <div class="alert-msg alert-error">❌ A system error occurred. Please try again later.</div>
        <%  } %>

        <form action="TransferCBEServlet" method="POST">
            <div class="input-group">
                <label>Receiver Account Number</label>
                <input type="text" name="receiverAcc" id="receiverAcc" 
                       maxlength="13" placeholder="Enter 13-digit account" 
                       oninput="inputChanged()" required>
                
                <button type="button" class="check-btn" onclick="checkAccount()">Verify Account</button>
            </div>
            
            <div id="statusBox" class="status-box status-pending">
                Status: Awaiting Verification
            </div>
            
            <div class="input-group">
                <label>Amount (ETB)</label>
                <input type="number" name="amount" step="0.01" min="1" placeholder="0.00" required>
            </div>
            
            <button type="submit" id="confirmBtn" class="btn btn-transfer" disabled>Confirm Transfer</button>
            <a href="dashboard.jsp" class="btn btn-back">← Back to Dashboard</a>
        </form>
    </div>
    
    <div class="footer-text">
        Secure Transaction Powered by Commercial Bank of Ethiopia
    </div>
</div>

</body>
</html>