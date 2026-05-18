<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.bank.db.AccountDAO, com.bank.model.Account, java.util.List, java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>CBE Admin Panel - Manage Accounts</title>
    <style>
        :root { --cbe-purple: #673ab7; --cbe-gold: #ffc107; }
        body { font-family: 'Segoe UI', Arial, sans-serif; margin: 0; background-color:burlywood; font-size: 16px; }
        
        /* ተጣባቂ ሄደር (Sticky Header) */
        .sticky-wrapper {
            position: sticky;
            top: 0;
            z-index: 1000;
            background-color: #f0f2f5; /* ከበስተጀርባው ጋር ተመሳሳይ */
        }

        .header { 
            background-color: var(--cbe-purple); 
            color: white; 
            padding: 15px; 
            text-align: center; 
            border-bottom: 4px solid var(--cbe-gold); 
            box-shadow: 0 2px 10px rgba(0,0,0,0.1); 
        }
        .header img { width: 50px; vertical-align: middle; border-radius: 50%; }
        
        /* Action Bar በሄደሩ ስር ሆኖ አብሮ እንዲጣበቅ ተደርጓል */
        .action-bar { 
            display: flex; justify-content: space-between; align-items: center; 
            background: white; padding: 15px 25px; margin: 0;
            box-shadow: 0 2px 5px rgba(0,0,0,0.1); flex-wrap: wrap; gap: 15px;
        }

        .container { padding: 20px 25px; }

        /* Search Box */
        .search-box input { padding: 12px; width: 350px; border: 2px solid #eee; border-radius: 25px; font-size: 15px; outline: none; transition: 0.3s; padding-left: 20px; }
        .search-box input:focus { border-color: var(--cbe-purple); box-shadow: 0 0 8px rgba(103, 58, 183, 0.2); }
        
        /* Buttons */
        .btn-group { display: flex; gap: 10px; }
        .btn { padding: 10px 20px; border: none; border-radius: 5px; color: white; font-weight: bold; cursor: pointer; font-size: 14px; transition: 0.3s; text-decoration: none; display: inline-block; }
        .btn-register { background: var(--cbe-purple); }
        .btn-history { background-color: #2c3e50; }
        .btn-refresh { background: #3498db; }
        .btn-logout { background: #e74c3c; }
        .btn:hover { opacity: 0.8; transform: translateY(-2px); box-shadow: 0 4px 8px rgba(0,0,0,0.1); }

        /* Table Style */
        .table-container { background: white; border-radius: 10px; overflow-x: auto; box-shadow: 0 4px 15px rgba(0,0,0,0.05); }
        table { width: 100%; border-collapse: collapse; min-width: 1100px; }
        th { background: #fcfcfc; color: #555; padding: 18px 15px; text-align: left; font-size: 14px; text-transform: uppercase; border-bottom: 3px solid var(--cbe-purple); }
        td { padding: 15px; border-bottom: 1px solid #eee; font-size: 15px; color: #333; }
        tr:hover { background-color: #f9f9ff; }

        .balance { color: #27ae60; font-weight: bold; font-size: 16px; }
        .date-text { font-size: 13px; color: #7f8c8d; }

        .alert { padding: 15px; border-radius: 8px; margin: 10px 25px; text-align: center; font-weight: bold; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
        .alert-success { background-color: #2ecc71; color: white; }
        .alert-info { background-color: #3498db; color: white; }
    </style>
</head>
<body>

    <!-- ተጣባቂው ክፍል እዚህ ይጀምራል -->
    <div class="sticky-wrapper">
        <div class="header">
            <img src="images/cbe_logo.jpg" alt="CBE Logo" onerror="this.src='https://via.placeholder.com/50'">
            <h2 style="display: inline; margin-left: 15px; vertical-align: middle;">CBE ADMIN CONTROL PANEL</h2>
        </div>

        <%-- Status Messages --%>
        <% if ("success".equals(request.getParameter("status"))) { %>
            <div class="alert alert-success" id="msg">✅ New Account Registered Successfully!</div>
        <% } else if ("updated".equals(request.getParameter("status"))) { %>
            <div class="alert alert-info" id="msg">🔄 Account Updated Successfully!</div>
        <% } %>

        <div class="action-bar">
            <div class="search-box">
                <input type="text" id="searchInput" onkeyup="filterTable()" placeholder="🔍 Search accounts...">
            </div>
            <div class="btn-group">
                <button class="btn btn-register" onclick="location.href='registration.jsp'">+ NEW ACCOUNT</button>
                <button class="btn btn-history" onclick="location.href='TransactionHistoryServlet'">HISTORY</button>
                <button class="btn btn-refresh" onclick="location.reload()">REFRESH</button>
                <button class="btn btn-logout" onclick="confirmLogout()">LOGOUT</button>
            </div>
        </div>
    </div>
    <!-- ተጣባቂው ክፍል እዚህ ያበቃል -->

    <div class="container">
        <div class="table-container">
            <table id="userTable">
                <thead>
                    <tr>
                        <th>Acc Number</th>
                        <th>Full Name</th>
                        <th>Phone</th>
                        <th>Email</th>
                        <th>Address</th>
                        <th>Balance (ETB)</th>
                        <th>PIN (Hashed)</th>
                        <th>Registered Date</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <%
                        try {
                            AccountDAO dao = new AccountDAO();
                            List<Account> accounts = dao.getAllAccounts();
                            if (accounts != null && !accounts.isEmpty()) {
                                SimpleDateFormat sdf = new SimpleDateFormat("MMM dd, yyyy");
                                for (Account a : accounts) {
                    %>
                    <tr>
                        <td><strong><%= a.getAccountNumber() %></strong></td>
                        <td><%= a.getAccountHolder() %></td>
                        <td><%= a.getPhoneNumber() %></td>
                        <td><%= a.getEmail() %></td>
                        <td><%= a.getAddress() %></td>
                        <td class="balance"><%= String.format("%,.2f", a.getBalance()) %></td>
                        <td>
                            <span style="font-family: monospace; color: #777; font-size: 11px;">
                                <%= (a.getPassword() != null) ? a.getPassword() : "---" %>
                            </span>
                        </td>
                        <td class="date-text"><%= (a.getCreatedAt() != null) ? sdf.format(a.getCreatedAt()) : "N/A" %></td>
                        <td>
                            <a href="EditAccountLoaderServlet?accNum=<%= a.getAccountNumber() %>" style="color: #6c5ce7; font-weight: bold; text-decoration: none;">EDIT</a>
                        </td>
                    </tr>
                    <%      
                                }
                            } else {
                    %>
                    <tr><td colspan="9" style="text-align:center; padding: 40px; color: #999;">No accounts found.</td></tr>
                    <%      
                            }
                        } catch (Exception e) {
                    %>
                    <tr><td colspan="9" style="text-align:center; color: red;">Error: <%= e.getMessage() %></td></tr>
                    <% } %>
                </tbody>
            </table>
        </div>
    </div>

    <script>
        // ሜሴጁ ከጥቂት ሰከንድ በኋላ እንዲጠፋ
        if(document.getElementById('msg')) {
            setTimeout(() => { document.getElementById('msg').style.display='none'; }, 4000);
        }

        function filterTable() {
            let input = document.getElementById("searchInput");
            let filter = input.value.toLowerCase();
            let tr = document.getElementById("userTable").getElementsByTagName("tr");
            for (let i = 1; i < tr.length; i++) {
                tr[i].style.display = tr[i].innerText.toLowerCase().includes(filter) ? "" : "none";
            }
        }

        function confirmLogout() {
            if (confirm("Are you sure you want to log out?")) {
                window.location.href = "LogoutServlet"; 
            }
        }
    </script>
</body>
</html>