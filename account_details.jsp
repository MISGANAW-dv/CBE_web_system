<%@page import="com.bank.model.Transaction"%>
<%@page import="java.util.List"%>
<%@page import="com.bank.db.AccountDAO"%>
<%@page import="com.bank.model.Account"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    // 1. ሴሽኑን መፈተሽ
    Account user = (Account) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("index.html");
        return;
    }
    AccountDAO dao = new AccountDAO();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CBE - My Account</title>
    <style>
        body { font-family: 'Segoe UI', sans-serif; background-color: yellowgreen; margin: 0; display: flex; justify-content: center; align-items: center; height: 100vh; }
        .mobile-frame { width: 380px; background-color: #6c3483; height: 680px; border-radius: 25px; display: flex; flex-direction: column; border: 8px solid #333; box-shadow: 0 15px 35px rgba(0,0,0,0.3); position: relative; }
        .header { text-align: center; padding: 30px 20px 15px; color: white; }
        .content { background-color: white; margin: 0 18px 15px; flex-grow: 1; border-radius: 15px; padding: 20px; overflow-y: auto; }
        .info-box { background: #fff; padding: 15px; border-radius: 12px; text-align: center; margin-bottom: 20px; border: 1px solid #f0f0f0; box-shadow: 0 2px 10px rgba(0,0,0,0.05); }
        .balance { font-size: 28px; color: #27ae60; font-weight: bold; margin-top: 8px; }
        .history-title { font-size: 13px; color: #6c3483; font-weight: bold; border-bottom: 2px solid #f4f4f4; padding-bottom: 8px; margin-bottom: 15px; text-transform: uppercase; letter-spacing: 1px; }
        .history-item { display: flex; justify-content: space-between; padding: 12px 0; border-bottom: 1px solid #f9f9f9; align-items: center; }
        
        /* የቀለም መለያዎች */
        .sent-text { color: #e74c3c; } /* ቀይ ለተላከ */
        .received-text { color: #2ecc71; } /* አረንጓዴ ለደረሰ */
        
        .back-btn { display: block; margin: 0 18px 20px; padding: 15px; background: #34495e; color: white; text-align: center; text-decoration: none; border-radius: 12px; font-weight: bold; transition: 0.3s; }
        .back-btn:hover { background: #2c3e50; }
    </style>
</head>
<body>
<div class="mobile-frame">
    <div class="header">
        <h2 style="font-size: 18px; margin: 0;">MY ACCOUNT DETAILS</h2>
    </div>
    
    <div class="content">
        <div class="info-box">
            <b style="font-size: 17px; color: #333;"><%= user.getAccountHolder() %></b><br>
            <small style="color: #888;">Acc No: <%= user.getAccountNumber() %></small>
            <div class="balance"><%= String.format("%.2f", user.getBalance()) %> <small style="font-size: 14px;">ETB</small></div>
        </div>

        <div class="history-title">Recent Transactions</div>
       <%
    // 2. ትራንዛክሽኖችን ከዳታቤዝ ማምጣት
    List<Transaction> recent = dao.getRecentTransactions(user.getAccountNumber());
    if (recent != null && !recent.isEmpty()) {
        for (Transaction t : recent) {
            
            /* 
               Logic FIX: 
               በ TransactionDAO ውስጥ ስትመዘግብ "Transfer", "CBE Birr", "Other Bank" እያልህ ነው።
               ስለዚህ ላኪው የአሁኑ ተጠቃሚ መሆኑን በማረጋገጥ Sent ወይም Received መሆኑን እንለያለን።
            */
            boolean isSent = t.getSenderAccount() != null && t.getSenderAccount().equals(user.getAccountNumber());

            String statusColorClass = isSent ? "sent-text" : "received-text";
            String sign = isSent ? "-" : "+";
            String label = isSent ? "Sent" : "Received";
%>
<div class="history-item">
    <div>
        <b class="<%= statusColorClass %>" style="font-size: 14px;"><%= label %></b>
        <div style="font-size: 10px; color: #aaa; margin-top: 3px;"><%= t.getTransactionDate() %></div>
    </div>
    <div style="text-align: right;">
        <b class="<%= statusColorClass %>" style="font-size: 15px;">
            <%= sign %><%= String.format("%.2f", t.getAmount()) %>
        </b>
        <small style="font-size: 10px; color: #aaa; display: block;">ETB</small>
    </div>
</div>
<% 
        } // የ loop መዝጊያ
    } else { 
%>
    <div style="text-align: center; margin-top: 40px;">
        <p style="color: #bbb; font-size: 13px;">No transactions found.</p>
    </div>
<% } %>
    </div>

    <a href="dashboard.jsp" class="back-btn">BACK TO DASHBOARD</a>
</div>
</body>
</html>