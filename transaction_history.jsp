<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.Vector" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>CBE - All Transaction History</title>
    <style>
        :root { --cbe-purple: #6c3483; --cbe-gold: #ffc107; --danger-red: #e74c3c; }
        
        body { 
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; 
            background-color: activecaption; 
            margin: 0; 
            padding: 0; /* Header-ው እንዲጣበቅ padding-ኑን እዚህ አጠፋሁት */
        }
        
        /* Fixed/Sticky Header Section */
        .header { 
            background-color: var(--cbe-purple); 
            color: white; 
            padding: 20px 40px; 
            text-align: center;
            box-shadow: 0 4px 15px rgba(0,0,0,0.2);
            position: sticky; /* ገጹ ሲንቀሳቀስ አብሮ የሚጣበቅ */
            top: 0;           /* ከላይ እንዲጣበቅ */
            z-index: 1000;    /* ከቴብሉ በላይ እንዲታይ */
            margin-bottom: 20px;
        }

        .header img { 
            width: 50px; 
            border-radius: 50%; 
            margin-bottom: 5px;
            border: 2px solid white;
            background: white;
        }

        .header h2 {
            margin: 0 0 15px 0;
            font-size: 24px;
            font-weight: bold;
        }

        /* Search and Refresh container */
        .action-bar {
            width: 100%;
            display: flex;
            justify-content: flex-start;
            gap: 15px;
            align-items: center;
        }

        .search-box { 
            padding: 10px 15px; 
            width: 30%; 
            border-radius: 6px; 
            border: none; 
            outline: none; 
            font-size: 15px;
        }

        /* Buttons */
        .btn {
            padding: 8px 18px;
            border: none;
            border-radius: 6px;
            font-weight: bold;
            cursor: pointer;
            text-decoration: none;
            transition: 0.3s;
            font-size: 13px;
        }

        .btn-refresh { background-color: #3498db; color: white; }
        
        /* Red Back Button */
        .btn-back { 
            position: absolute;
            right: 40px;
            bottom: 20px; 
            background-color: var(--danger-red); 
            color: white; 
        }
        
        .btn:hover { opacity: 0.9; transform: scale(1.02); }

        /* Table Area Padding */
        .table-container {
            padding: 0 20px 20px 20px;
        }

        table { 
            width: 100%; 
            border-collapse: collapse; 
            background: white; 
            border-radius: 12px; 
            overflow: hidden; 
            box-shadow: 0 5px 20px rgba(0,0,0,0.05); 
        }
        
        th, td { padding: 15px; text-align: center; border-bottom: 1px solid #eee; }
        th { background-color: #f8f9fa; color: var(--cbe-purple); font-weight: bold; text-transform: uppercase; font-size: 12px; }
        tr:hover { background-color: #f9f2ff; }
        .amount-cell { color: #28a745; font-weight: bold; }
        .id-badge { background: #eee; padding: 4px 8px; border-radius: 4px; font-size: 11px; }

    </style>
</head>
<body>

<div class="header">
    <img src="images/cbe_logo.jpg" alt="CBE Logo" onerror="this.src='https://via.placeholder.com/50/FFFFFF/6c3483?text=CBE'">
    <h2>Transaction History</h2>
    
    <a href="admin_dashboard.jsp" class="btn btn-back">Back to Dashboard</a>
    
    <div class="action-bar">
        <input type="text" id="searchInput" class="search-box" onkeyup="filterTable()" placeholder="🔍 Search by Account Number...">
        <button class="btn btn-refresh" onclick="location.reload()">REFRESH</button>
    </div>
</div>

<div class="table-container">
    <table id="historyTable">
        <thead>
            <tr>
                <th>ID</th>
                <th>Sender Acc</th>
                <th>Receiver Acc</th>
                <th>Type</th>
                <th>Amount</th>
                <th>Description</th>
                <th>Date</th>
            </tr>
        </thead>
        <tbody>
            <% 
                Vector<Vector> data = (Vector<Vector>) request.getAttribute("transactionData");
                if (data != null && !data.isEmpty()) {
                    for (Vector row : data) {
            %>
            <tr>
                <td><span class="id-badge">#<%= row.get(0) %></span></td>
                <td><strong><%= row.get(1) %></strong></td>
                <td><strong><%= row.get(2) != null ? row.get(2) : "N/A" %></strong></td>
                <td><%= row.get(3) %></td>
                <td class="amount-cell"><%= row.get(4) %> ETB</td>
                <td><%= row.get(5) %></td>
                <td><small style="color: #666;"><%= row.get(6) %></small></td>
            </tr>
            <% 
                    }
                } else { 
            %>
            <tr>
                <td colspan="7" style="padding: 60px; color: #999; font-style: italic; font-size: 18px;">
                    No transaction records found in the database.
                </td>
            </tr>
            <% } %>
        </tbody>
    </table>
</div>

<script>
function filterTable() {
    var input, filter, table, tr, td1, td2, i, txtValue1, txtValue2;
    input = document.getElementById("searchInput");
    filter = input.value.toUpperCase();
    table = document.getElementById("historyTable");
    tr = table.getElementsByTagName("tr");

    for (i = 1; i < tr.length; i++) {
        td1 = tr[i].getElementsByTagName("td")[1]; 
        td2 = tr[i].getElementsByTagName("td")[2]; 
        
        if (td1 || td2) {
            txtValue1 = td1.textContent || td1.innerText;
            txtValue2 = td2.textContent || td2.innerText;
            
            if (txtValue1.toUpperCase().indexOf(filter) > -1 || txtValue2.toUpperCase().indexOf(filter) > -1) {
                tr[i].style.display = "";
            } else {
                tr[i].style.display = "none";
            }
        }
    }
}
</script>

</body>
</html>